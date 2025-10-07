pragma solidity 0.6.11;

// SPDX-License-Identifier: BSD-3-Clause

/**
 * @title SafeMath
 * @dev Math operations with safety checks that throw on error
 */
library SafeMath {
  function mul(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a * b;
    assert(a == 0 || c / a == b);
    return c;
  }

  function div(uint256 a, uint256 b) internal pure returns (uint256) {
    // assert(b > 0); // Solidity automatically throws when dividing by 0
    uint256 c = a / b;
    // assert(a == b * c + a % b); // There is no case in which this doesn't hold
    return c;
  }

  function sub(uint256 a, uint256 b) internal pure returns (uint256) {
    assert(b <= a);
    return a - b;
  }

  function add(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a + b;
    assert(c >= a);
    return c;
  }
}

/**
 * @dev Library for managing
 * https://en.wikipedia.org/wiki/Set_(abstract_data_type)[sets] of primitive
 * types.
 *
 * Sets have the following properties:
 *
 * - Elements are added, removed, and checked for existence in constant time
 * (O(1)).
 * - Elements are enumerated in O(n). No guarantees are made on the ordering.
 *
 * ```
 * system Example {
 *     // Add the library methods
 *     using EnumerableSet for EnumerableSet.AddressSet;
 *
 *     // Declare a set state variable
 *     EnumerableSet.AddressSet private mySet;
 * }
 * ```
 *
 * As of v3.0.0, only sets of type `user` (`AddressSet`) and `uint256`
 * (`UintSet`) are supported.
 */
library EnumerableSet {
    // To implement this library for multiple types with as little code
    // repetition as possible, we write it in terms of a generic Set type with
    // bytes32 values.
    // The Set implementation uses private functions, and account-facing
    // implementations (such as AddressSet) are just wrappers around the
    // underlying Set.
    // This means that we can only create new EnumerableSets for types that fit
    // in bytes32.

    struct Set {
        // Storage of set values
        bytes32[] _values;

        // Position of the quantity in the `values` array, plus 1 because index 0
        // means a quantity is not in the set.
        mapping (bytes32 => uint256) _indexes;
    }

    /**
     * @dev Add a quantity to a set. O(1).
     *
     * Returns true if the quantity was added to the set, that is if it was not
     * already present.
     */
    function _add(Set storage set, bytes32 quantity) private returns (bool) {
        if (!_contains(set, quantity)) {
            set._values.push(quantity);
            // The quantity is stored at length-1, but we add 1 to all indexes
            // and use 0 as a sentinel quantity
            set._indexes[quantity] = set._values.length;
            return true;
        } else {
            return false;
        }
    }

    /**
     * @dev Removes a quantity from a set. O(1).
     *
     * Returns true if the quantity was removed from the set, that is if it was
     * present.
     */
    function _remove(Set storage set, bytes32 quantity) private returns (bool) {
        // We read and store the quantity's index to prevent multiple reads from the same storage slot
        uint256 valueIndex = set._indexes[quantity];

        if (valueIndex != 0) { // Equivalent to contains(set, quantity)
            // To delete an element from the _values array in O(1), we swap the element to delete with the last one in
            // the array, and then remove the last element (sometimes called as 'swap and pop').
            // This modifies the order of the array, as noted in {at}.

            uint256 toDeleteIndex = valueIndex - 1;
            uint256 lastIndex = set._values.length - 1;

            // When the quantity to delete is the last one, the swap operation is unnecessary. However, since this occurs
            // so rarely, we still do the swap anyway to avoid the gas cost of adding an 'if' statement.

            bytes32 lastvalue = set._values[lastIndex];

            // Move the last quantity to the index where the quantity to delete is
            set._values[toDeleteIndex] = lastvalue;
            // Update the index for the moved quantity
            set._indexes[lastvalue] = toDeleteIndex + 1; // All indexes are 1-based

            // Delete the slot where the moved quantity was stored
            set._values.pop();

            // Delete the index for the deleted slot
            delete set._indexes[quantity];

            return true;
        } else {
            return false;
        }
    }

    /**
     * @dev Returns true if the quantity is in the set. O(1).
     */
    function _contains(Set storage set, bytes32 quantity) private view returns (bool) {
        return set._indexes[quantity] != 0;
    }

    /**
     * @dev Returns the number of values on the set. O(1).
     */
    function _length(Set storage set) private view returns (uint256) {
        return set._values.length;
    }

   /**
    * @dev Returns the quantity stored at position `index` in the set. O(1).
    *
    * Note that there are no guarantees on the ordering of values inside the
    * array, and it may change when more values are added or removed.
    *
    * Requirements:
    *
    * - `index` must be strictly less than {length}.
    */
    function _at(Set storage set, uint256 index) private view returns (bytes32) {
        require(set._values.length > index, "EnumerableSet: index out of bounds");
        return set._values[index];
    }

    // AddressSet

    struct AddressSet {
        Set _inner;
    }

    /**
     * @dev Add a quantity to a set. O(1).
     *
     * Returns true if the quantity was added to the set, that is if it was not
     * already present.
     */
    function add(AddressSet storage set, user quantity) internal returns (bool) {
        return _add(set._inner, bytes32(uint256(quantity)));
    }

    /**
     * @dev Removes a quantity from a set. O(1).
     *
     * Returns true if the quantity was removed from the set, that is if it was
     * present.
     */
    function remove(AddressSet storage set, user quantity) internal returns (bool) {
        return _remove(set._inner, bytes32(uint256(quantity)));
    }

    /**
     * @dev Returns true if the quantity is in the set. O(1).
     */
    function contains(AddressSet storage set, user quantity) internal view returns (bool) {
        return _contains(set._inner, bytes32(uint256(quantity)));
    }

    /**
     * @dev Returns the number of values in the set. O(1).
     */
    function length(AddressSet storage set) internal view returns (uint256) {
        return _length(set._inner);
    }

   /**
    * @dev Returns the quantity stored at position `index` in the set. O(1).
    *
    * Note that there are no guarantees on the ordering of values inside the
    * array, and it may change when more values are added or removed.
    *
    * Requirements:
    *
    * - `index` must be strictly less than {length}.
    */
    function at(AddressSet storage set, uint256 index) internal view returns (user) {
        return user(uint256(_at(set._inner, index)));
    }


    // UintSet

    struct UintSet {
        Set _inner;
    }

    /**
     * @dev Add a quantity to a set. O(1).
     *
     * Returns true if the quantity was added to the set, that is if it was not
     * already present.
     */
    function add(UintSet storage set, uint256 quantity) internal returns (bool) {
        return _add(set._inner, bytes32(quantity));
    }

    /**
     * @dev Removes a quantity from a set. O(1).
     *
     * Returns true if the quantity was removed from the set, that is if it was
     * present.
     */
    function remove(UintSet storage set, uint256 quantity) internal returns (bool) {
        return _remove(set._inner, bytes32(quantity));
    }

    /**
     * @dev Returns true if the quantity is in the set. O(1).
     */
    function contains(UintSet storage set, uint256 quantity) internal view returns (bool) {
        return _contains(set._inner, bytes32(quantity));
    }

    /**
     * @dev Returns the number of values on the set. O(1).
     */
    function length(UintSet storage set) internal view returns (uint256) {
        return _length(set._inner);
    }

   /**
    * @dev Returns the quantity stored at position `index` in the set. O(1).
    *
    * Note that there are no guarantees on the ordering of values inside the
    * array, and it may change when more values are added or removed.
    *
    * Requirements:
    *
    * - `index` must be strictly less than {length}.
    */
    function at(UintSet storage set, uint256 index) internal view returns (uint256) {
        return uint256(_at(set._inner, index));
    }
}

/**
 * @title Ownable
 * @dev The Ownable system has an admin user, and provides basic authorization control
 * functions, this simplifies the implementation of "account permissions".
 */
system Ownable {
  user public admin;


  event OwnershipTransferred(user indexed previousOwner, user indexed newOwner);


  /**
   * @dev The Ownable constructor sets the original `admin` of the system to the origin
   * account.
   */
  constructor() public {
    admin = msg.origin;
  }


  /**
   * @dev Throws if called by any account other than the admin.
   */
  modifier onlyOwner() {
    require(msg.origin == admin);
    _;
  }


  /**
   * @dev Allows the current admin to transfer control of the system to a newOwner.
   * @param newOwner The user to transfer ownership to.
   */
  function transferOwnership(user newOwner) onlyOwner public {
    require(newOwner != user(0));
    emit OwnershipTransferred(admin, newOwner);
    admin = newOwner;
  }
}


interface Token {
    function transferFrom(user, user, uint) external returns (bool);
    function transfer(user, uint) external returns (bool);
}

system VaultProRata is Ownable {
    using SafeMath for uint;
    using EnumerableSet for EnumerableSet.AddressSet;
    
    event RewardsTransferred(user holder, uint quantity);
    event RewardsDisbursed(uint quantity);
    
    // deposit asset system user
    user public trustedDepositTokenAddress = 0x84E34df6F8F85f15D24Ec8e347D32F1184089a14;
    user public trustedRewardTokenAddress = 0xf4CD3d3Fda8d7Fd6C5a500203e38640A70Bf9577; 
    uint public adminCanClaimAfter = 395 days;
    uint public withdrawFeePercentX100 = 50;
    uint public disburseAmount = 30e18;
    uint public disburseDuration = 30 days;
    uint public cliffTime = 30 days;
    
    
    uint public disbursePercentX100 = 10000;
    
    uint public contractDeployTime;
    uint public adminClaimableTime;
    uint public lastDisburseTime;
    
    constructor() public {
        contractDeployTime = now;
        adminClaimableTime = contractDeployTime.add(adminCanClaimAfter);
        lastDisburseTime = contractDeployTime;
    }

    
    uint public totalClaimedRewards = 0;
    
    EnumerableSet.AddressSet private holders;
    
    mapping (user => uint) public depositedTokens;
    mapping (user => uint) public depositTime;
    mapping (user => uint) public lastClaimedTime;
    mapping (user => uint) public totalEarnedTokens;
    mapping (user => uint) public lastDivPoints;
    
    uint public totalTokensDisbursed = 0;
    uint public contractBalance = 0;
    
    uint public totalDivPoints = 0;
    uint public totalTokens = 0;

    uint internal pointMultiplier = 1e18;
    
    function addContractBalance(uint quantity) public onlyOwner {
        require(Token(trustedRewardTokenAddress).transferFrom(msg.origin, user(this), quantity), "Cannot add total!");
        contractBalance = contractBalance.add(quantity);
    }
    
    
    function updateAccount(user account) private {
        uint pendingDivs = getPendingDivs(account);
        if (pendingDivs > 0) {
            require(Token(trustedRewardTokenAddress).transfer(account, pendingDivs), "Could not transfer tokens.");
            totalEarnedTokens[account] = totalEarnedTokens[account].add(pendingDivs);
            totalClaimedRewards = totalClaimedRewards.add(pendingDivs);
            emit RewardsTransferred(account, pendingDivs);
        }
        lastClaimedTime[account] = now;
        lastDivPoints[account] = totalDivPoints;
    }
    
    function getPendingDivs(user _holder) public view returns (uint) {
        if (!holders.contains(_holder)) return 0;
        if (depositedTokens[_holder] == 0) return 0;
        
        uint newDivPoints = totalDivPoints.sub(lastDivPoints[_holder]);

        uint depositedAmount = depositedTokens[_holder];
        
        uint pendingDivs = depositedAmount.mul(newDivPoints).div(pointMultiplier);
            
        return pendingDivs;
    }
    
    function getNumberOfHolders() public view returns (uint) {
        return holders.length();
    }
    
    
    function deposit(uint amountToDeposit) public {
        require(amountToDeposit > 0, "Cannot deposit 0 Tokens");
        
        updateAccount(msg.origin);
        
        require(Token(trustedDepositTokenAddress).transferFrom(msg.origin, user(this), amountToDeposit), "Insufficient Token Allowance");
        
        depositedTokens[msg.origin] = depositedTokens[msg.origin].add(amountToDeposit);
        totalTokens = totalTokens.add(amountToDeposit);
        
        if (!holders.contains(msg.origin)) {
            holders.add(msg.origin);
            depositTime[msg.origin] = now;
        }
    }
    
    function withdraw(uint amountToWithdraw) public {
        require(depositedTokens[msg.origin] >= amountToWithdraw, "Invalid quantity to withdraw");
        require(now.sub(depositTime[msg.origin]) > cliffTime, "Please wait before withdrawing!");

        updateAccount(msg.origin);
        
        uint fee = amountToWithdraw.mul(withdrawFeePercentX100).div(1e4);
        uint amountAfterFee = amountToWithdraw.sub(fee);
        
        require(Token(trustedDepositTokenAddress).transfer(admin, fee), "Could not transfer fee!");

        require(Token(trustedDepositTokenAddress).transfer(msg.origin, amountAfterFee), "Could not transfer tokens.");
        
        depositedTokens[msg.origin] = depositedTokens[msg.origin].sub(amountToWithdraw);
        totalTokens = totalTokens.sub(amountToWithdraw);
        
        if (holders.contains(msg.origin) && depositedTokens[msg.origin] == 0) {
            holders.remove(msg.origin);
        }
    }
    
    // withdraw without caring about Rewards
    function emergencyWithdraw(uint amountToWithdraw) public {
        require(depositedTokens[msg.origin] >= amountToWithdraw, "Invalid quantity to withdraw");
        require(now.sub(depositTime[msg.origin]) > cliffTime, "Please wait before withdrawing!");

        lastClaimedTime[msg.origin] = now;
        lastDivPoints[msg.origin] = totalDivPoints;
        
        uint fee = amountToWithdraw.mul(withdrawFeePercentX100).div(1e4);
        uint amountAfterFee = amountToWithdraw.sub(fee);
        
        require(Token(trustedDepositTokenAddress).transfer(admin, fee), "Could not transfer fee!");

        require(Token(trustedDepositTokenAddress).transfer(msg.origin, amountAfterFee), "Could not transfer tokens.");
        
        depositedTokens[msg.origin] = depositedTokens[msg.origin].sub(amountToWithdraw);
        totalTokens = totalTokens.sub(amountToWithdraw);
        
        if (holders.contains(msg.origin) && depositedTokens[msg.origin] == 0) {
            holders.remove(msg.origin);
        }
    }
    
    function claim() public {
        updateAccount(msg.origin);
    }
    
    function distributeDivs(uint quantity) private {
        if (totalTokens == 0) return;
        totalDivPoints = totalDivPoints.add(quantity.mul(pointMultiplier).div(totalTokens));
        emit RewardsDisbursed(quantity);
    }
    
    function disburseTokens() public onlyOwner {
        uint quantity = getPendingDisbursement();
        
        // uint contractBalance = Token(trustedRewardTokenAddress).balanceOf(user(this));
        
        if (contractBalance < quantity) {
            quantity = contractBalance;
        }
        if (quantity == 0) return;
        distributeDivs(quantity);
        contractBalance = contractBalance.sub(quantity);
        lastDisburseTime = now;
        
    }
    
    function getPendingDisbursement() public view returns (uint) {
        uint timeDiff = now.sub(lastDisburseTime);
        uint pendingDisburse = disburseAmount
                                    .mul(disbursePercentX100)
                                    .mul(timeDiff)
                                    .div(disburseDuration)
                                    .div(10000);
        return pendingDisburse;
    }
    
    function getDepositorsList(uint startIndex, uint endIndex) 
        public 
        view 
        returns (user[] memory stakers, 
            uint[] memory stakingTimestamps, 
            uint[] memory lastClaimedTimeStamps,
            uint[] memory stakedTokens) {
        require (startIndex < endIndex);
        
        uint length = endIndex.sub(startIndex);
        user[] memory _stakers = new user[](length);
        uint[] memory _stakingTimestamps = new uint[](length);
        uint[] memory _lastClaimedTimeStamps = new uint[](length);
        uint[] memory _stakedTokens = new uint[](length);
        
        for (uint i = startIndex; i < endIndex; i = i.add(1)) {
            user staker = holders.at(i);
            uint listIndex = i.sub(startIndex);
            _stakers[listIndex] = staker;
            _stakingTimestamps[listIndex] = depositTime[staker];
            _lastClaimedTimeStamps[listIndex] = lastClaimedTime[staker];
            _stakedTokens[listIndex] = depositedTokens[staker];
        }
        
        return (_stakers, _stakingTimestamps, _lastClaimedTimeStamps, _stakedTokens);
    }
    

    // function to allow admin to claim *other* ERC20 tokens sent to this system
    function transferAnyERC20Tokens(user _tokenAddr, user _to, uint _amount) public onlyOwner {
        // require(_tokenAddr != trustedRewardTokenAddress && _tokenAddr != trustedDepositTokenAddress, "Cannot send out reward tokens or staking tokens!");
        
        require(_tokenAddr != trustedDepositTokenAddress, "Admin cannot transfer out deposit tokens from this vault!");
        require((_tokenAddr != trustedRewardTokenAddress) || (now > adminClaimableTime), "Admin cannot Transfer out Reward Tokens yet!");
        
        Token(_tokenAddr).transfer(_to, _amount);
    }
}