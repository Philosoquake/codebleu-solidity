pragma solidity 0.6.11;
library SafeMath {
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");
        return c;
    }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;
        return c;
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }
        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");
        return c;
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        return c;
    }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}
library Address {
    function isContract(address account) internal view returns (bool) {
        uint256 size;
        assembly { size := extcodesize(account) }
        return size > 0;
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }
    function functionCall(address target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function functionCallWithValue(address target, bytes memory data, uint256 value, string memory errorMessage) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        return _functionCallWithValue(target, data, value, errorMessage);
    }
    function _functionCallWithValue(address target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-contract");
        (bool success, bytes memory returndata) = target.call{ value: weiValue }(data);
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
library SafeERC20 {
    using SafeMath for uint256;
    using Address for address;
    function safeTransfer(IERC20 token, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transfer.selector, to, value));
    }
    function safeTransferFrom(IERC20 token, address from, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeWithSelector(token.transferFrom.selector, from, to, value));
    }
    function safeApprove(IERC20 token, address spender, uint256 value) internal {
        require((value == 0) || (token.allowance(address(this), spender) == 0),
            "SafeERC20: approve from non-zero to non-zero allowance"
        );
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, value));
    }
    function safeIncreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 newAllowance = token.allowance(address(this), spender).add(value);
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
    }
    function safeDecreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 newAllowance = token.allowance(address(this), spender).sub(value, "SafeERC20: decreased allowance below zero");
        _callOptionalReturn(token, abi.encodeWithSelector(token.approve.selector, spender, newAllowance));
    }
    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        bytes memory returndata = address(token).functionCall(data, "SafeERC20: low-level call failed");
        if (returndata.length > 0) {
            require(abi.decode(returndata, (bool)), "SafeERC20: ERC20 operation did not succeed");
        }
    }
}
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
interface IUniswapV2Router {
    function WETH() external pure returns (address);
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);
    function swapExactETHForTokens(uint amountOutMin, address[] calldata path, address to, uint deadline)
        external
        payable
        returns (uint[] memory amounts);
    function getAmountsOut(uint amountIn, address[] calldata path) external view returns (uint[] memory amounts);
}
contract ReentrancyGuard {
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;
    uint256 private _status;
    constructor () internal {
        _status = _NOT_ENTERED;
    }
    modifier nonReentrant() {
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");
        _status = _ENTERED;
        _;
        _status = _NOT_ENTERED;
    }
}
contract Ownable {
    address private _owner;
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    constructor () internal {
        address msgSender = msg.sender;
        _owner = msgSender;
        emit OwnershipTransferred(address(0), msgSender);
    }
    function owner() public view returns (address) {
        return _owner;
    }
    modifier onlyOwner() {
        require(_owner == msg.sender, "Ownable: caller is not the owner");
        _;
    }
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}
contract Subscription is Ownable, ReentrancyGuard {
    using SafeMath for uint;
    using SafeERC20 for IERC20;
    using Address for address;
    modifier noContractsAllowed() {
        require(!(address(msg.sender).isContract()) && tx.origin == msg.sender, "No Contracts Allowed!");
        _;
    }
    uint public subscriptionFeeInDai = 75e18;
    uint public constant SLIPPAGE_TOLERANCE_X_100 = 3e2;
    uint public constant ONE_HUNDRED_X_100 = 100e2;
    address public constant TRUSTED_PLATFORM_TOKEN_ADDRESS = 0x961C8c0B1aaD0c0b10a51FeF6a867E3091BCef17;
    address public constant TRUSTED_DAI_ADDRESS = 0x6B175474E89094C44Da98b954EedeAC495271d0F;
    event SupportedTokenAdded(address tokenAddress);
    event SupportedTokenRemoved(address tokenAddress);
    event SubscriptionFeeSet(uint amountDai);
    event Subscribe(address indexed account, uint platformTokenAmount);
    event Unsubscribe(address indexed account, uint platformTokenAmount);
    mapping (address => bool) public isTokenSupported;
    mapping (address => uint) public subscriptionPlatformTokenAmount;
    IUniswapV2Router public immutable uniswapRouterV2;
    constructor () public {
        uniswapRouterV2  = IUniswapV2Router(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D);
    }
    function addSupportedToken(address tokenAddress) external noContractsAllowed onlyOwner {
        isTokenSupported[tokenAddress] = true;
        emit SupportedTokenAdded(tokenAddress);
    }
    function removeSupportedToken(address tokenAddress) external noContractsAllowed onlyOwner {
        isTokenSupported[tokenAddress] = false;
        emit SupportedTokenRemoved(tokenAddress);
    }
    function setSubscriptionFee(uint newSubscriptionFeeInDai) external noContractsAllowed onlyOwner {
        subscriptionFeeInDai = newSubscriptionFeeInDai;
        emit SubscriptionFeeSet(newSubscriptionFeeInDai);
    }
    function subscribe(address tokenAddress, uint amount) external noContractsAllowed nonReentrant {
        require(isTokenSupported[tokenAddress], "Token not supported!");
        require(subscriptionPlatformTokenAmount[msg.sender] == 0, "Already subscribed!");
        uint minTokenAmount = getEstimatedTokenSubscriptionAmount(tokenAddress);
        require(amount >= minTokenAmount, "Amount less than fee!");
        IERC20(tokenAddress).safeTransferFrom(msg.sender, address(this), amount);
        IERC20(tokenAddress).safeApprove(address(uniswapRouterV2), 0);
        IERC20(tokenAddress).safeApprove(address(uniswapRouterV2), amount);
        uint oldPlatformTokenBalance = IERC20(TRUSTED_PLATFORM_TOKEN_ADDRESS).balanceOf(address(this));
        address[] memory path;
        if (tokenAddress == uniswapRouterV2.WETH()) {
            path = new address[](2);
            path[0] = tokenAddress;
            path[1] = TRUSTED_PLATFORM_TOKEN_ADDRESS;
        } else {
            path = new address[](3);
            path[0] = tokenAddress;
            path[1] = uniswapRouterV2.WETH();
            path[2] = TRUSTED_PLATFORM_TOKEN_ADDRESS;
        }
        uint estimatedAmountOut = uniswapRouterV2.getAmountsOut(amount, path)[path.length - 1];
        uint minAmountOut = estimatedAmountOut.mul(ONE_HUNDRED_X_100.sub(SLIPPAGE_TOLERANCE_X_100)).div(ONE_HUNDRED_X_100);
        uniswapRouterV2.swapExactTokensForTokens(amount, minAmountOut, path, address(this), block.timestamp);
        uint newPlatformTokenBalance = IERC20(TRUSTED_PLATFORM_TOKEN_ADDRESS).balanceOf(address(this));
        uint platformTokensReceived = newPlatformTokenBalance.sub(oldPlatformTokenBalance);
        subscriptionPlatformTokenAmount[msg.sender] = platformTokensReceived;
        emit Subscribe(msg.sender, platformTokensReceived);
    }
    function unsubscribe() external noContractsAllowed nonReentrant {
        uint subscribedPlatformTokenAmount = subscriptionPlatformTokenAmount[msg.sender];
        require(subscribedPlatformTokenAmount > 0, "Not subscribed yet!");
        subscriptionPlatformTokenAmount[msg.sender] = 0;
        IERC20(TRUSTED_PLATFORM_TOKEN_ADDRESS).safeTransfer(msg.sender, subscribedPlatformTokenAmount);
        emit Unsubscribe(msg.sender, subscribedPlatformTokenAmount);
    }
    function getEstimatedTokenSubscriptionAmount(address tokenAddress) public view returns (uint) {
        if (tokenAddress == TRUSTED_DAI_ADDRESS) return subscriptionFeeInDai;
        address[] memory path;
        if (tokenAddress == uniswapRouterV2.WETH()) {
            path = new address[](2);
            path[0] = TRUSTED_DAI_ADDRESS;
            path[1] = tokenAddress;
        } else {
            path = new address[](3);
            path[0] = TRUSTED_DAI_ADDRESS;
            path[1] = uniswapRouterV2.WETH();
            path[2] = tokenAddress;
        }
        return uniswapRouterV2.getAmountsOut(subscriptionFeeInDai, path)[path.length - 1];
    }
}