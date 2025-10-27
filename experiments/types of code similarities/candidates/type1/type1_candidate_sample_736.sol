pragma solidity ^0.8.4;
import "../open-zeppelin/interfaces/IERC20.sol";
import "../open-zeppelin/libraries/SafeERC20.sol";
import "../open-zeppelin/utils/Ownable.sol";
contract TokenVesting is Ownable {
    using SafeERC20 for IERC20;
    IERC20 public pal;
    address public beneficiary;
    uint256 public start;
    uint256 public cliff;
    uint256 public duration;
    bool public initialized = false;
    bool public accepted;
    bool public revocable;
    bool public revoked;
    uint256 public lockedAmount;
    uint256 public totalReleasedAmount;
    event TokensReleased(uint256 releasedAmount);
    event TokenVestingRevoked(uint256 revokedAmount);
    event LockAccepted();
    event LockCanceled();
    modifier onlyBeneficiary() {
        require(msg.sender == beneficiary, "TokenVesting: Caller not beneficiary");
        _;
    }
    modifier onlyIfAccepted() {
        require(initialized && accepted, "TokenVesting: Vesting not accepted");
        _;
    }
    constructor(
        address _admin,
        address _palAddress
    ){
        require(_admin != address(0), "TokenVesting: admin is address zero");
        require(_palAddress != address(0), "TokenVesting: incorrect PAL address");
        pal = IERC20(_palAddress);
        transferOwnership(_admin);
    }
    function initialize(
        address _beneficiary,
        uint256 _lockedAmount,
        uint256 _startTimestamp,
        uint256 _cliffDuration,
        uint256 _duration,
        bool _revocable
    ) external onlyOwner {
        require(initialized == false, "TokenVesting: Already initialized");
        require(_beneficiary != address(0), "TokenVesting: beneficiary is address zero");
        require(_lockedAmount > 0, "TokenVesting: locked amount is null");
        require(_duration > 0, "TokenVesting: duration is null");
        require(_cliffDuration <= _duration, "TokenVesting: cliff longer than duration");
        require(_startTimestamp + _duration > block.timestamp, "TokenVesting: incorrect vesting dates");
        beneficiary = _beneficiary;
        lockedAmount = _lockedAmount;
        start = _startTimestamp;
        cliff = _cliffDuration;
        duration = _duration;
        revocable = _revocable;
        initialized = true;
    }
    function acceptLock() external onlyBeneficiary {
        require(initialized, "TokenVesting: Contract not initialized");
        require(lockedAmount == pal.balanceOf(address(this)), "TokenVesting: Token amount not correct");
        accepted = true;
        emit LockAccepted();
    }
    function cancelLock() external onlyOwner {
        require(accepted == false, "TokenVesting: Cannot cancel accepted contract");
        pal.safeTransfer(owner(), pal.balanceOf(address(this)));
        emit LockCanceled();
    }
    function release() external onlyIfAccepted onlyBeneficiary {
        uint256 unreleasedAmount = _releasableAmount();
        require(unreleasedAmount > 0, "TokenVesting: No tokens to release");
        totalReleasedAmount = totalReleasedAmount + unreleasedAmount;
        pal.safeTransfer(beneficiary, unreleasedAmount);
        emit TokensReleased(unreleasedAmount);
    }
    function releasableAmount() external view returns (uint256){
        return _releasableAmount();
    }
    function _vestedAmount() private view returns (uint256) {
        if (block.timestamp < start + cliff || !accepted) {
            return 0;
        } else if (block.timestamp >= start + duration || revoked) {
            return pal.balanceOf(address(this)) + totalReleasedAmount;
        } else {
            return (lockedAmount * (block.timestamp - start)) / duration;
        }
    }
    function _releasableAmount() private view returns (uint256) {
        return _vestedAmount() - totalReleasedAmount;
    }
    function recoverERC20(address tokenAddress, uint256 tokenAmount) external onlyBeneficiary {
        require(tokenAddress != address(pal), "TokenVesting: Cannot recover locked tokens");
        IERC20(tokenAddress).safeTransfer(beneficiary, tokenAmount);
    }
    function revoke() external onlyOwner {
        require(revocable, "TokenVesting: Not revocable");
        require(!revoked, "TokenVesting: Already revoked");
        uint256 remaingingAmount = pal.balanceOf(address(this));
        uint256 unreleasedAmount = _releasableAmount();
        uint256 revokedAmount = remaingingAmount - unreleasedAmount;
        revoked = true;
        pal.safeTransfer(owner(), revokedAmount);
        emit TokenVestingRevoked(revokedAmount);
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
import "../interfaces/IERC20.sol";
import "../utils/Address.sol";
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
import "./Context.sol";
abstract contract Ownable is Context {
    address private _owner;
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    constructor() {
        _setOwner(_msgSender());
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(address(0));
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _setOwner(newOwner);
    }
    function _setOwner(address newOwner) private {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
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
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}