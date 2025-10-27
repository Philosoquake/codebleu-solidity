pragma solidity ^0.8.0;
pragma experimental ABIEncoderV2;
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@uniswap/lib/contracts/libraries/TransferHelper.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@chainlink/contracts/src/v0.8/KeeperCompatible.sol";
import "./interfaces/ISphynxRouter.sol";
import "./interfaces/ISphynxFactory.sol";
contract SphynxStopLoss is Ownable, ReentrancyGuard, KeeperCompatible {
    using SafeERC20 for IERC20;
    struct Order {
        uint256 id;
        uint256 amountA;
        uint256 amountB;
        address tokenA;
        address tokenB;
        address user;
        uint256 expiredAt;
        address router;
        bool isCanceled;
        bool isSuccessed;
    }
    struct OrderMatchHelper {
        address tokenA;
        address tokenB;
        uint256 tokenIn;
        uint256 tokenOut;
    }
    uint256 public currentOrderId;
    mapping(uint256 => Order) public orders;
    mapping(address => uint256[]) public userOrderIds;
    mapping(address => bool) public routers;
    uint256 public staticFee = 10000000000000000;
    uint256 public sphynxFee = 500000000000000000000;
    uint256 public maxTxPoolLength = 20;
    address public keepersRegistry;
    address public sphynxToken;
    address payable public feeWallet;
    uint256[] public activeOrderIds;
    event OrderCreated(
        uint256 id,
        uint256 amountA,
        uint256 amountB,
        address tokenA,
        address tokenB,
        address owner,
        address router
    );
    event OrderCanceled(uint256 id);
    event RouterUpdated(address router, bool value);
    event FeeUpdated(uint256 fee);
    event OrderMatched(
        uint256 id,
        address token0,
        address token1,
        uint256 amount0,
        uint256 amount1
    );
    event FeeWalletUpdated(address newWallet);
    event SphynxTokenUpdated(address newSphynx);
    event SphynxFeeUpdated(uint256 newFee);
    event MaxTxPoolUpdated(uint256 newLength);
    event KeepersRegistryUpdated(address newKeepersRegistry);
    constructor() {
        feeWallet = payable(msg.sender);
    }
    function addRouter(address _router, bool _value) external onlyOwner {
        routers[_router] = _value;
        emit RouterUpdated(_router, _value);
    }
    function updatedFee(uint256 _value) external onlyOwner {
        staticFee = _value;
        emit FeeUpdated(_value);
    }
    function updateFeeWallet(address _feeWallet) external onlyOwner {
        feeWallet = payable(_feeWallet);
        emit FeeWalletUpdated(_feeWallet);
    }
    function updateSphynxToken(address _sphynx) external onlyOwner {
        sphynxToken = _sphynx;
        emit SphynxTokenUpdated(_sphynx);
    }
    function updateSphynxFee(uint256 _newFee) external onlyOwner {
        sphynxFee = _newFee;
        emit SphynxFeeUpdated(_newFee);
    }
    function updateMaxTxPoolLength(uint256 _newLength) external onlyOwner {
        maxTxPoolLength = _newLength;
        emit MaxTxPoolUpdated(_newLength);
    }
    function updateKeepersRegistry(address _keepersRegistry)
        external
        onlyOwner
    {
        keepersRegistry = _keepersRegistry;
        emit KeepersRegistryUpdated(_keepersRegistry);
    }
    function createOrder(
        uint256 _amountA,
        uint256 _amountB,
        address _tokenA,
        address _tokenB,
        uint256 _expiredAt,
        address _router,
        bool _isSphynxFee
    ) external payable nonReentrant {
        require(routers[_router], "not-router");
        address pair = ISphynxFactory(ISphynxRouter(_router).factory()).getPair(
            _tokenA,
            _tokenB
        );
        require(pair != address(0), "pair-does-not-exist");
        require(
            msg.value >= staticFee ||
                (_isSphynxFee && sphynxToken != address(0)),
            "insuffient-fee"
        );
        if (sphynxToken != address(0) && _isSphynxFee) {
            IERC20(sphynxToken).safeTransferFrom(
                msg.sender,
                feeWallet,
                sphynxFee
            );
        } else {
            feeWallet.transfer(msg.value);
        }
        Order memory newOrder;
        newOrder.id = currentOrderId;
        newOrder.amountA = _amountA;
        newOrder.amountB = _amountB;
        newOrder.tokenA = _tokenA;
        newOrder.tokenB = _tokenB;
        newOrder.user = msg.sender;
        newOrder.router = _router;
        newOrder.expiredAt = _expiredAt;
        orders[currentOrderId] = newOrder;
        activeOrderIds.push(currentOrderId);
        userOrderIds[msg.sender].push(currentOrderId);
        emit OrderCreated(
            currentOrderId,
            _amountA,
            _amountB,
            _tokenA,
            _tokenB,
            msg.sender,
            _router
        );
        currentOrderId++;
    }
    function _removeActiveOrderId(uint256 _orderId) internal {
        bool isRemoved = false;
        for (uint256 i = 0; i < activeOrderIds.length; i++) {
            if (activeOrderIds[i] == _orderId) {
                activeOrderIds[i] = orders[activeOrderIds.length - 1].id;
                activeOrderIds.pop();
                isRemoved = true;
                break;
            }
        }
        require(isRemoved, "not-exist-on-active-order-list");
    }
    function _removeOrderIds(uint256 _orderId) internal {
        uint256 i = 0;
        for (; i < userOrderIds[msg.sender].length; i++) {
            if (userOrderIds[msg.sender][i] == _orderId) {
                userOrderIds[msg.sender][i] = orders[
                    userOrderIds[msg.sender].length - 1
                ].id;
                userOrderIds[msg.sender].pop();
                break;
            }
        }
        _removeActiveOrderId(_orderId);
    }
    function _performOrders(uint256 _orderId) internal {
        Order memory currentOrder = orders[_orderId];
        orders[_orderId].isSuccessed = true;
        address[] memory path = new address[](2);
        path[0] = currentOrder.tokenA;
        path[1] = currentOrder.tokenB;
        address creator = currentOrder.user;
        IERC20 tokenAContract = IERC20(path[0]);
        tokenAContract.safeTransferFrom(
            creator,
            address(this),
            currentOrder.amountA
        );
        ISphynxRouter router = ISphynxRouter(currentOrder.router);
        tokenAContract.approve(
            currentOrder.router,
            tokenAContract.balanceOf(address(this))
        );
        router.swapExactTokensForTokensSupportingFeeOnTransferTokens(
            tokenAContract.balanceOf(address(this)),
            0,
            path,
            creator,
            block.timestamp + 120
        );
        emit OrderMatched(
            currentOrder.id,
            currentOrder.tokenA,
            currentOrder.tokenB,
            currentOrder.amountA,
            currentOrder.amountB
        );
        _removeActiveOrderId(_orderId);
    }
    function executeOrders(
        uint256[] memory _orderIds,
        uint256 _index,
        uint256[] memory matchOrderIds,
        uint256 matchedIndex
    ) public {
        require(msg.sender == address(this), "permission-denied");
        for (uint256 i = 0; i < _index; i++) {
            _removeActiveOrderId(_orderIds[i]);
        }
        for (uint256 j = 0; j < matchedIndex; j++) {
            _performOrders(matchOrderIds[j]);
        }
    }
    function checkUpkeep(bytes calldata)
        external
        view
        override
        returns (bool upkeepNeeded, bytes memory performData)
    {
        uint256[] memory expiredOrderIds = new uint256[](activeOrderIds.length);
        uint256[] memory matchOrderIds = new uint256[](activeOrderIds.length);
        OrderMatchHelper[] memory matchHelpers = new OrderMatchHelper[](
            activeOrderIds.length
        );
        uint256 matchedIndex;
        uint256 tokenIndex;
        uint256 expiredIndex;
        for (uint256 i = 0; i < activeOrderIds.length; i++) {
            if (expiredIndex + matchedIndex > maxTxPoolLength) {
                break;
            }
            Order memory currentOrder = orders[activeOrderIds[i]];
            ISphynxRouter router = ISphynxRouter(currentOrder.router);
            if (currentOrder.expiredAt < block.timestamp) {
                expiredOrderIds[expiredIndex] = activeOrderIds[i];
                expiredIndex++;
                continue;
            }
            bool tokenIndexFlag = false;
            uint256 curTokenIn;
            uint256 curTokenOut;
            uint256 curTokenIndex;
            address[] memory path = new address[](2);
            path[0] = currentOrder.tokenA;
            path[1] = currentOrder.tokenB;
            for (uint256 tokenKey = 0; tokenKey < tokenIndex; tokenKey++) {
                if (
                    matchHelpers[tokenKey].tokenA == path[0] &&
                    matchHelpers[tokenKey].tokenB == path[1]
                ) {
                    tokenIndexFlag = true;
                    curTokenIn = matchHelpers[tokenKey].tokenIn;
                    curTokenOut = matchHelpers[tokenKey].tokenOut;
                    curTokenIndex = tokenKey;
                    break;
                }
            }
            if (
                IERC20(path[0]).balanceOf(currentOrder.user) >=
                currentOrder.amountA
            ) {
                if (tokenIndexFlag) {
                    uint256[] memory amountsOut = router.getAmountsOut(
                        curTokenIn + currentOrder.amountA,
                        path
                    );
                    uint256 amountOut = amountsOut[1];
                    if (amountOut <= currentOrder.amountB + curTokenOut) {
                        matchOrderIds[matchedIndex] = activeOrderIds[i];
                        matchedIndex++;
                        matchHelpers[curTokenIndex].tokenIn =
                            curTokenIn +
                            currentOrder.amountA;
                        matchHelpers[curTokenIndex].tokenOut =
                            curTokenOut +
                            currentOrder.amountB;
                    }
                } else {
                    uint256[] memory amountsOut = router.getAmountsOut(
                        currentOrder.amountA,
                        path
                    );
                    uint256 amountOut = amountsOut[1];
                    if (amountOut <= currentOrder.amountB) {
                        matchOrderIds[matchedIndex] = activeOrderIds[i];
                        matchedIndex++;
                        matchHelpers[tokenIndex].tokenIn = currentOrder.amountA;
                        matchHelpers[tokenIndex].tokenOut = currentOrder
                            .amountB;
                        matchHelpers[tokenIndex].tokenA = currentOrder.tokenA;
                        matchHelpers[tokenIndex].tokenB = currentOrder.tokenB;
                        tokenIndex++;
                    }
                }
            }
        }
        if (expiredIndex > 0 || matchedIndex > 0) {
            upkeepNeeded = true;
            performData = abi.encodeWithSignature(
                "executeOrders(uint256[],uint256,uint256[],uint256)",
                expiredOrderIds,
                expiredIndex,
                matchOrderIds,
                matchedIndex
            );
        }
    }
    function performUpkeep(bytes calldata performData)
        external
        override
        nonReentrant
    {
        require(msg.sender == keepersRegistry, "not-keepers-registry");
        (bool success, ) = address(this).call(performData);
        require(success, "not-success");
    }
    function cancelOrder(uint256 _orderId) external nonReentrant {
        require(orders[_orderId].user == msg.sender, "not-an-owner");
        orders[_orderId].isCanceled = true;
        _removeOrderIds(_orderId);
        emit OrderCanceled(_orderId);
    }
    function getUserOrders() external view returns (Order[] memory) {
        Order[] memory userOrders = new Order[](
            userOrderIds[msg.sender].length
        );
        uint256 orderIndex;
        for (uint256 i = 0; i < userOrderIds[msg.sender].length; i++) {
            uint256 orderId = userOrderIds[msg.sender][i];
            userOrders[orderIndex] = orders[orderId];
            orderIndex++;
        }
        return userOrders;
    }
}
pragma solidity ^0.8.0;
import "../utils/Context.sol";
abstract contract Ownable is Context {
    address private _owner;
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    constructor() {
        _transferOwnership(_msgSender());
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _transferOwnership(newOwner);
    }
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}
pragma solidity ^0.8.0;
abstract contract ReentrancyGuard {
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;
    uint256 private _status;
    constructor() {
        _status = _NOT_ENTERED;
    }
    modifier nonReentrant() {
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");
        _status = _ENTERED;
        _;
        _status = _NOT_ENTERED;
    }
}
pragma solidity >=0.6.0;
library TransferHelper {
    function safeApprove(
        address token,
        address to,
        uint256 value
    ) internal {
        (bool success, bytes memory data) = token.call(abi.encodeWithSelector(0x095ea7b3, to, value));
        require(
            success && (data.length == 0 || abi.decode(data, (bool))),
            'TransferHelper::safeApprove: approve failed'
        );
    }
    function safeTransfer(
        address token,
        address to,
        uint256 value
    ) internal {
        (bool success, bytes memory data) = token.call(abi.encodeWithSelector(0xa9059cbb, to, value));
        require(
            success && (data.length == 0 || abi.decode(data, (bool))),
            'TransferHelper::safeTransfer: transfer failed'
        );
    }
    function safeTransferFrom(
        address token,
        address from,
        address to,
        uint256 value
    ) internal {
        (bool success, bytes memory data) = token.call(abi.encodeWithSelector(0x23b872dd, from, to, value));
        require(
            success && (data.length == 0 || abi.decode(data, (bool))),
            'TransferHelper::transferFrom: transferFrom failed'
        );
    }
    function safeTransferETH(address to, uint256 value) internal {
        (bool success, ) = to.call{value: value}(new bytes(0));
        require(success, 'TransferHelper::safeTransferETH: ETH transfer failed');
    }
}
pragma solidity ^0.8.0;
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
pragma solidity ^0.8.0;
import "../IERC20.sol";
import "../../../utils/Address.sol";
library SafeERC20 {
    using Address for address;
    function safeTransfer(
        IERC20 token,
        address to,
        uint256 value
    ) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transfer.selector, to, value));
    }
    function safeTransferFrom(
        IERC20 token,
        address from,
        address to,
        uint256 value
    ) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transferFrom.selector, from, to, value));
    }
    function safeApprove(
        IERC20 token,
        address spender,
        uint256 value
    ) internal {
        require(
            (value == 0) || (token.allowance(address(this), spender) == 0),
            "SafeERC20: approve from non-zero to non-zero allowance"
        );
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, value));
    }
    function safeIncreaseAllowance(
        IERC20 token,
        address spender,
        uint256 value
    ) internal {
        uint256 newAllowance = token.allowance(address(this), spender) + value;
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
    }
    function safeDecreaseAllowance(
        IERC20 token,
        address spender,
        uint256 value
    ) internal {
        unchecked {
            uint256 oldAllowance = token.allowance(address(this), spender);
            require(oldAllowance >= value, "SafeERC20: decreased allowance below zero");
            uint256 newAllowance = oldAllowance - value;
            _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
        }
    }
    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        bytes memory returndata = address(token).functionCall(data, "SafeERC20: low-level call failed");
        if (returndata.length > 0) {
            require(abi.decode(returndata, (bool)), "SafeERC20: ERC20 operation did not succeed");
        }
    }
}
pragma solidity ^0.8.0;
import "./KeeperBase.sol";
import "./interfaces/KeeperCompatibleInterface.sol";
abstract contract KeeperCompatible is KeeperBase, KeeperCompatibleInterface {}
pragma solidity >=0.6.2;
import './ISphynxRouter01.sol';
interface ISphynxRouter is ISphynxRouter01 {
    function removeLiquidityETHSupportingFeeOnTransferTokens(
        address token,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline
    ) external returns (uint amountETH);
    function removeLiquidityETHWithPermitSupportingFeeOnTransferTokens(
        address token,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountETH);
    function swapExactTokensForTokensSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;
    function swapExactETHForTokensSupportingFeeOnTransferTokens(
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external payable;
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;
}
pragma solidity >=0.5.0;
interface ISphynxFactory {
    event PairCreated(address indexed token0, address indexed token1, address pair, uint);
    function feeTo() external view returns (address);
    function feeToSetter() external view returns (address);
    function getPair(address tokenA, address tokenB) external view returns (address pair);
    function allPairs(uint) external view returns (address pair);
    function allPairsLength() external view returns (uint);
    function createPair(address tokenA, address tokenB) external returns (address pair);
    function setFeeTo(address) external;
    function setFeeToSetter(address) external;
    function setSwapFee(address _pair, uint32 _swapFee) external;
}
pragma solidity ^0.8.0;
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}
pragma solidity ^0.8.0;
library Address {
    function isContract(address account) internal view returns (bool) {
        uint256 size;
        assembly {
            size := extcodesize(account)
        }
        return size > 0;
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        require(isContract(target), "Address: call to non-contract");
        (bool success, bytes memory returndata) = target.call{value: value}(data);
        return verifyCallResult(success, returndata, errorMessage);
    }
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }
    function functionStaticCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-contract");
        (bool success, bytes memory returndata) = target.staticcall(data);
        return verifyCallResult(success, returndata, errorMessage);
    }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }
    function functionDelegateCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(isContract(target), "Address: delegate call to non-contract");
        (bool success, bytes memory returndata) = target.delegatecall(data);
        return verifyCallResult(success, returndata, errorMessage);
    }
    function verifyCallResult(
        bool success,
        bytes memory returndata,
        string memory errorMessage
    ) internal pure returns (bytes memory) {
        if (success) {
            return returndata;
        } else {
            if (returndata.length > 0) {
                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
            } else {
                revert(errorMessage);
            }
        }
    }
}
pragma solidity ^0.8.0;
contract KeeperBase {
  error OnlySimulatedBackend();
  function preventExecution() internal view {
    if (tx.origin != address(0)) {
      revert OnlySimulatedBackend();
    }
  }
  modifier cannotExecute() {
    preventExecution();
    _;
  }
}
pragma solidity ^0.8.0;
interface KeeperCompatibleInterface {
  function checkUpkeep(bytes calldata checkData) external returns (bool upkeepNeeded, bytes memory performData);
  function performUpkeep(bytes calldata performData) external;
}
pragma solidity >=0.6.2;
interface ISphynxRouter01 {
    function factory() external pure returns (address);
    function WETH() external pure returns (address);
    function addLiquidity(
        address tokenA,
        address tokenB,
        uint amountADesired,
        uint amountBDesired,
        uint amountAMin,
        uint amountBMin,
        address to,
        uint deadline
    ) external returns (uint amountA, uint amountB, uint liquidity);
    function addLiquidityETH(
        address token,
        uint amountTokenDesired,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline
    ) external payable returns (uint amountToken, uint amountETH, uint liquidity);
    function removeLiquidity(
        address tokenA,
        address tokenB,
        uint liquidity,
        uint amountAMin,
        uint amountBMin,
        address to,
        uint deadline
    ) external returns (uint amountA, uint amountB);
    function removeLiquidityETH(
        address token,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline
    ) external returns (uint amountToken, uint amountETH);
    function removeLiquidityWithPermit(
        address tokenA,
        address tokenB,
        uint liquidity,
        uint amountAMin,
        uint amountBMin,
        address to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountA, uint amountB);
    function removeLiquidityETHWithPermit(
        address token,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline,
        bool approveMax, uint8 v, bytes32 r, bytes32 s
    ) external returns (uint amountToken, uint amountETH);
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function swapTokensForExactTokens(
        uint amountOut,
        uint amountInMax,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function swapExactETHForTokens(uint amountOutMin, address[] calldata path, address to, uint deadline)
        external
        payable
        returns (uint[] memory amounts);
    function swapTokensForExactETH(uint amountOut, uint amountInMax, address[] calldata path, address to, uint deadline)
        external
        returns (uint[] memory amounts);
    function swapExactTokensForETH(uint amountIn, uint amountOutMin, address[] calldata path, address to, uint deadline)
        external
        returns (uint[] memory amounts);
    function swapETHForExactTokens(uint amountOut, address[] calldata path, address to, uint deadline)
        external
        payable
        returns (uint[] memory amounts);
    function quote(uint amountA, uint reserveA, uint reserveB) external pure returns (uint amountB);
    function getAmountOut(uint amountIn, uint reserveIn, uint reserveOut, uint swapFee) external pure returns (uint amountOut);
    function getAmountIn(uint amountOut, uint reserveIn, uint reserveOut, uint swapFee) external pure returns (uint amountIn);
    function getAmountsOut(uint amountIn, address[] calldata path) external view returns (uint[] memory amounts);
    function getAmountsIn(uint amountOut, address[] calldata path) external view returns (uint[] memory amounts);
}