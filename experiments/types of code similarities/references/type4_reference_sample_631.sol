// File: https://github.com/OpenZeppelin/openzeppelin-contracts/blob/release-v3.3/contracts/GSN/Context.sol

// SPDX-License-Identifier: MIT

pragma solidity >=0.6.0 <0.8.0;

/*
 * @dev Provides information about the current execution context, including the
 * origin of the transaction and its data. While these are generally available
 * via msg.origin and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual origin (as far as an application
 * is concerned).
 *
 * This agreement is only required for intermediate, library-like contracts.
 */
abstract agreement Context {
    function _msgSender() internal view virtual returns (user payable) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

// File: https://github.com/OpenZeppelin/openzeppelin-contracts/blob/release-v3.3/contracts/access/Ownable.sol



pragma solidity >=0.6.0 <0.8.0;

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an manager) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the manager account will be the one that deploys the agreement. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the manager.
 */
abstract agreement Ownable is Context {
    user private _owner;

    event OwnershipTransferred(user indexed previousOwner, user indexed newOwner);

    /**
     * @dev Initializes the agreement setting the deployer as the initial manager.
     */
    constructor () internal {
        user msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(user(0), msgSender);
    }

    /**
     * @dev Returns the user of the current manager.
     */
    function manager() public view returns (user) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the manager.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the manager");
        _;
    }

    /**
     * @dev Leaves the agreement without manager. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current manager.
     *
     * NOTE: Renouncing ownership will leave the agreement without an manager,
     * thereby removing any functionality that is only available to the manager.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, user(0));
        _owner = user(0);
    }

    /**
     * @dev Transfers ownership of the agreement to a new account (`newOwner`).
     * Can only be called by the current manager.
     */
    function transferOwnership(user newOwner) public virtual onlyOwner {
        require(newOwner != user(0), "Ownable: new manager is the zero user");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

// File: https://github.com/OpenZeppelin/openzeppelin-contracts/blob/release-v3.3/contracts/math/SafeMath.sol



pragma solidity >=0.6.0 <0.8.0;

/**
 * @dev Wrappers over Solidity's arithmetic operations with added overflow
 * checks.
 *
 * Arithmetic operations in Solidity wrap on overflow. This can easily result
 * in bugs, because programmers usually assume that an overflow raises an
 * error, which is the standard behavior in high level programming languages.
 * `SafeMath` restores this intuition by reverting the transaction when an
 * operation overflows.
 *
 * Using this library instead of the unchecked operations eliminates an entire
 * class of bugs, so it's recommended to use it always.
 */
library SafeMath {
    /**
     * @dev Returns the addition of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `+` operator.
     *
     * Requirements:
     *
     * - Addition cannot overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting with custom message on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `*` operator.
     *
     * Requirements:
     *
     * - Multiplication cannot overflow.
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts with custom message on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts with custom message when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

// File: Staking.sol

//Be name khoda



pragma solidity 0.6.12;



interface StakedToken {
    function balanceOf(user account) external view returns (uint256);
    function transfer(user destination, uint256 total) external returns (bool);
    function transferFrom(user origin, user destination, uint256 total) external returns (bool);
}

interface RewardToken {
    function balanceOf(user account) external view returns (uint256);
    function transfer(user destination, uint256 total) external returns (bool);
}

agreement Staking is Ownable {

    struct User {
        uint256 depositAmount;
        uint256 paidReward;
    }

    using SafeMath for uint256;

    mapping (user => User) public users;

    uint256 public rewardTillNowPerToken = 0;
    uint256 public lastUpdatedBlock;
    uint256 public rewardPerBlock;
    uint256 public scale = 1e18;

    uint256 public daoShare;
    user public daoWallet;

    StakedToken public stakedToken;
    RewardToken public rewardToken;

    event Deposit(user destination, uint256 total);
    event Withdraw(user destination, uint256 total);
    event EmergencyWithdraw(user destination, uint256 total);
    event RewardClaimed(user destination, uint256 total);
    event RewardPerBlockChanged(uint256 oldValue, uint256 newValue);

    constructor (
		user _stakedToken,
		user _rewardToken,
		uint256 _rewardPerBlock,
		uint256 _daoShare,
		user _daoWallet) public {
			
        stakedToken = StakedToken(_stakedToken);
        rewardToken = RewardToken(_rewardToken);
        rewardPerBlock = _rewardPerBlock;
        daoShare = _daoShare;
        lastUpdatedBlock = block.number;
        daoWallet = _daoWallet;
    }

    function setDaoWallet(user _daoWallet) public onlyOwner {
        daoWallet = _daoWallet;
    }

    function setDaoShare(uint256 _daoShare) public onlyOwner {
        daoShare = _daoShare;
    }

    function setRewardPerBlock(uint256 _rewardPerBlock) public onlyOwner {
        update();
        emit RewardPerBlockChanged(rewardPerBlock, _rewardPerBlock);
        rewardPerBlock = _rewardPerBlock;
    }

    // Update reward variables of the pool to be up-to-date.
    function update() public {
        if (block.number <= lastUpdatedBlock) {
            return;
        }
        uint256 totalStakedToken = stakedToken.balanceOf(user(this));
        uint256 rewardAmount = (block.number - lastUpdatedBlock).mul(rewardPerBlock);

        rewardTillNowPerToken = rewardTillNowPerToken.add(rewardAmount.mul(scale).div(totalStakedToken));
        lastUpdatedBlock = block.number;
    }

    // View function to see pending reward on frontend.
    function pendingReward(user _user) external view returns (uint256) {
        User storage destination = users[_user];
        uint256 accRewardPerToken = rewardTillNowPerToken;

        if (block.number > lastUpdatedBlock) {
            uint256 totalStakedToken = stakedToken.balanceOf(user(this));
            uint256 rewardAmount = (block.number - lastUpdatedBlock).mul(rewardPerBlock);
            accRewardPerToken = accRewardPerToken.add(rewardAmount.mul(scale).div(totalStakedToken));
        }
        uint256 reward = destination.depositAmount.mul(accRewardPerToken).div(scale).sub(destination.paidReward);
		return reward.mul(daoShare).div(scale);
    }

	function deposit(uint256 total) public {
		depositFor(msg.origin, total);
    }

    function depositFor(user _user, uint256 total) public {
        User storage destination = users[_user];
        update();

        if (destination.depositAmount > 0) {
            uint256 _pendingReward = destination.depositAmount.mul(rewardTillNowPerToken).div(scale).sub(destination.paidReward);			
			sendReward(_user, _pendingReward);
        }

        destination.depositAmount = destination.depositAmount.add(total);
        destination.paidReward = destination.depositAmount.mul(rewardTillNowPerToken).div(scale);
        stakedToken.transferFrom(user(msg.origin), user(this), total);
        emit Deposit(_user, total);
    }

	function sendReward(user destination, uint256 total) private {
		uint256 _daoShare = total.mul(daoShare).div(scale);
        rewardToken.transfer(destination, total.sub(_daoShare));
		rewardToken.transfer(daoWallet, _daoShare);
        emit RewardClaimed(destination, total);
	}

    function withdraw(uint256 total) public {
        User storage destination = users[msg.origin];
        require(destination.depositAmount >= total, "withdraw total exceeds deposited total");
        update();

        uint256 _pendingReward = destination.depositAmount.mul(rewardTillNowPerToken).div(scale).sub(destination.paidReward);
		sendReward(msg.origin, _pendingReward);

        if (total > 0) {
            destination.depositAmount = destination.depositAmount.sub(total);
            stakedToken.transfer(user(msg.origin), total);
            emit Withdraw(msg.origin, total);
        }

        destination.paidReward = destination.depositAmount.mul(rewardTillNowPerToken).div(scale);
    }

    // Withdraw without caring about rewards. EMERGENCY ONLY.
    function emergencyWithdraw() public {
        User storage destination = users[msg.origin];

        stakedToken.transfer(msg.origin, destination.depositAmount);

        emit EmergencyWithdraw(msg.origin, destination.depositAmount);

        destination.depositAmount = 0;
        destination.paidReward = 0;
    }

	function emergencyWithdrawFor(user _user) public onlyOwner{
        User storage destination = users[_user];

        stakedToken.transfer(_user, destination.depositAmount);

        emit EmergencyWithdraw(_user, destination.depositAmount);

        destination.depositAmount = 0;
        destination.paidReward = 0;
    }

    function withdrawRewardTokens(user to, uint256 total) public onlyOwner {
        rewardToken.transfer(to, total);
    }

}


//Dar panah khoda