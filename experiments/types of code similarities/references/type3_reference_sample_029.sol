// File: contracts/StopLoss.sol



// SPDX-License-Identifier: MIT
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
    uint256 public staticFee = 10000000000000000; // 0.01 BNB INITIAL FEE
    uint256 public sphynxFee = 500000000000000000000; // 500 SPHYNX TOKEN INITIAL FEE
    uint256 public maxTxPoolLength = 20; // Initial max Tx Length
    address public keepersRegistry; // Keepers Registry Contract address for performUpkeep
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

    function safeTransfer(
        address token,
        address to,
        uint256 value
    ) internal {
        // bytes4(keccak256(bytes('transfer(address,uint256)')));
        (bool success, bytes memory data) = token.call(abi.encodeWithSelector(0xa9059cbb, to, value));
        require(
            success && (data.length == 0 || abi.decode(data, (bool))),
            'TransferHelper::safeTransfer: transfer failed'
        );
    }
    function safeApprove(
        IERC20 token,
        address spender,
        uint256 value
    ) internal {
        // safeApprove should only be called when setting an initial allowance,
        // or when resetting it to zero. To increase and decrease it, use
        // 'safeIncreaseAllowance' and 'safeDecreaseAllowance'
        require(
            (value == 0) || (token.allowance(address(this), spender) == 0),
            "SafeERC20: approve from non-zero to non-zero allowance"
        );
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, value));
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
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
  function preventExecution() internal view {
    if (tx.origin != address(0)) {
      revert OnlySimulatedBackend();
    }
    function setSwapFee(address _pair, uint32 _swapFee) external;
}
    function owner() public view virtual returns (address) {
        return _owner;
    }
    function cancelOrder(uint256 _orderId) external nonReentrant {
        require(orders[_orderId].user == msg.sender, "not-an-owner");
        orders[_orderId].isCanceled = true;
        _removeOrderIds(_orderId);
        emit OrderCanceled(_orderId);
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
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;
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
    function safeTransferETH(address to, uint256 value) internal {
        (bool success, ) = to.call{value: value}(new bytes(0));
        require(success, 'TransferHelper::safeTransferETH: ETH transfer failed');
    }
    function updateMaxTxPoolLength(uint256 _newLength) external onlyOwner {
        maxTxPoolLength = _newLength;
        emit MaxTxPoolUpdated(_newLength);
    }
    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) external returns (bool);

    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);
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
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function updatedFee(uint256 _value) external onlyOwner {
        staticFee = _value;
        emit FeeUpdated(_value);
    }
    function updateSphynxFee(uint256 _newFee) external onlyOwner {
        sphynxFee = _newFee;
        emit SphynxFeeUpdated(_newFee);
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
    function safeTransferFrom(
        IERC20 token,
        address from,
        address to,
        uint256 value
    ) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transferFrom.selector, from, to, value));
    }
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }
    function updateFeeWallet(address _feeWallet) external onlyOwner {
        feeWallet = payable(_feeWallet);
        emit FeeWalletUpdated(_feeWallet);
    }
    function addRouter(address _router, bool _value) external onlyOwner {
        routers[_router] = _value;
        emit RouterUpdated(_router, _value);
    }
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
     * `private` function that does the actual work.
     */
    modifier nonReentrant() {
        // On the first call to nonReentrant, _notEntered will be true
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");

        // Any calls to nonReentrant after this point will fail
        _status = _ENTERED;

        _;

        // By storing the original value once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _status = _NOT_ENTERED;
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _transferOwnership(newOwner);
    }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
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
                // check if it's reach max Tx length
                break;
            }
    function safeTransferFrom(
        address token,
        address from,
        address to,
        uint256 value
    ) internal {
        // bytes4(keccak256(bytes('transferFrom(address,address,uint256)')));
        (bool success, bytes memory data) = token.call(abi.encodeWithSelector(0x23b872dd, from, to, value));
        require(
            success && (data.length == 0 || abi.decode(data, (bool))),
            'TransferHelper::transferFrom: transferFrom failed'
        );
    }
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        assembly {
            size := extcodesize(account)
        }
    function safeIncreaseAllowance(
        IERC20 token,
        address spender,
        uint256 value
    ) internal {
        uint256 newAllowance = token.allowance(address(this), spender) + value;
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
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
    function updateSphynxToken(address _sphynx) external onlyOwner {
        sphynxToken = _sphynx;
        emit SphynxTokenUpdated(_sphynx);
    }
  function performUpkeep(bytes calldata performData) external;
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
    function getAmountsIn(uint amountOut, address[] calldata path) external view returns (uint[] memory amounts);
}
    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        // We need to perform a low level call here, to bypass Solidity's return data size checking mechanism, since
        // we're implementing it ourselves. We use {Address.functionCall} to perform this call, which verifies that
        // the target address contains contract code and also asserts for success in the low-level call.

        bytes memory returndata = address(token).functionCall(data, "SafeERC20: low-level call failed");
        if (returndata.length > 0) {
            // Return data is optional
            require(abi.decode(returndata, (bool)), "SafeERC20: ERC20 operation did not succeed");
        }
    function safeApprove(
        address token,
        address to,
        uint256 value
    ) internal {
        // bytes4(keccak256(bytes('approve(address,uint256)')));
        (bool success, bytes memory data) = token.call(abi.encodeWithSelector(0x095ea7b3, to, value));
        require(
            success && (data.length == 0 || abi.decode(data, (bool))),
            'TransferHelper::safeApprove: approve failed'
        );
    }
    function verifyCallResult(
        bool success,
        bytes memory returndata,
        string memory errorMessage
    ) internal pure returns (bytes memory) {
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly

                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
    function safeTransfer(
        IERC20 token,
        address to,
        uint256 value
    ) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transfer.selector, to, value));
    }