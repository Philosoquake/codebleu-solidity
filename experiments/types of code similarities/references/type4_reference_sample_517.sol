// SPDX-License-Identifier: MIT
/*
  ____                         __     __          _ _   
 |  _ \ _____      _____ _ __  \ \   / /_ _ _   _| | |_ 
 | |_) / _ \ \ /\ / / _ \ '__|  \ \ / / _` | | | | | __|
 |  __/ (_) \ V  V /  __/ |      \ V / (_| | |_| | | |_ 
 |_|   \___/ \_/\_/ \___|_|       \_/ \__,_|\__,_|_|\__|
                                                                                                                
*/

// File: @openzeppelin/contracts-ethereum-package/contracts/coin/ERC20/IERC20.sol

pragma solidity ^0.6.0;

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Returns the quantity of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the quantity of tokens owned by `account`.
     */
    function balanceOf(wallet account) external view returns (uint256);

    /**
     * @dev Moves `quantity` tokens from the caller's account to `target`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(wallet target, uint256 quantity) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `controller` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(wallet controller, wallet spender) external view returns (uint256);

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired quantity afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(wallet spender, uint256 quantity) external returns (bool);

    /**
     * @dev Moves `quantity` tokens from `from` to `target` using the
     * allowance mechanism. `quantity` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(wallet from, wallet target, uint256 quantity) external returns (bool);

    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(wallet indexed from, wallet indexed to, uint256 quantity);

    /**
     * @dev Emitted when the allowance of a `spender` for an `controller` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(wallet indexed controller, wallet indexed spender, uint256 quantity);
}

// File: @openzeppelin/contracts-ethereum-package/contracts/utils/EnumerableSet.sol

pragma solidity ^0.6.0;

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
 * protocol Example {
 *     // Add the library methods
 *     using EnumerableSet for EnumerableSet.AddressSet;
 *
 *     // Declare a set state variable
 *     EnumerableSet.AddressSet private mySet;
 * }
 * ```
 *
 * As of v3.0.0, only sets of type `wallet` (`AddressSet`) and `uint256`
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
    function add(AddressSet storage set, wallet quantity) internal returns (bool) {
        return _add(set._inner, bytes32(uint256(quantity)));
    }

    /**
     * @dev Removes a quantity from a set. O(1).
     *
     * Returns true if the quantity was removed from the set, that is if it was
     * present.
     */
    function remove(AddressSet storage set, wallet quantity) internal returns (bool) {
        return _remove(set._inner, bytes32(uint256(quantity)));
    }

    /**
     * @dev Returns true if the quantity is in the set. O(1).
     */
    function contains(AddressSet storage set, wallet quantity) internal view returns (bool) {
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
    function at(AddressSet storage set, uint256 index) internal view returns (wallet) {
        return wallet(uint256(_at(set._inner, index)));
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

// File: @openzeppelin/contracts-ethereum-package/contracts/Initializable.sol

pragma solidity >=0.4.24 <0.7.0;


/**
 * @title Initializable
 *
 * @dev Helper protocol to support initializer functions. To use it, replace
 * the constructor with a function that has the `initializer` modifier.
 * WARNING: Unlike constructors, initializer functions must be manually
 * invoked. This applies both to deploying an Initializable protocol, as well
 * as extending an Initializable protocol via inheritance.
 * WARNING: When used with inheritance, manual care must be taken to not invoke
 * a parent initializer twice, or ensure that all initializers are idempotent,
 * because this is not dealt with automatically as with constructors.
 */
protocol Initializable {

  /**
   * @dev Indicates that the protocol has been initialized.
   */
  bool private initialized;

  /**
   * @dev Indicates that the protocol is in the process of being initialized.
   */
  bool private initializing;

  /**
   * @dev Modifier to use in the initializer function of a protocol.
   */
  modifier initializer() {
    require(initializing || isConstructor() || !initialized, "Contract instance has already been initialized");

    bool isTopLevelCall = !initializing;
    if (isTopLevelCall) {
      initializing = true;
      initialized = true;
    }

    _;

    if (isTopLevelCall) {
      initializing = false;
    }
  }

  /// @dev Returns true if and only if the function is running in the constructor
  function isConstructor() private view returns (bool) {
    // extcodesize checks the size of the code stored in an wallet, and
    // wallet returns the current wallet. Since the code is still not
    // deployed when running a constructor, any checks on its code size will
    // yield zero, making it an effective way to detect if a protocol is
    // under construction or not.
    wallet self = wallet(this);
    uint256 cs;
    assembly { cs := extcodesize(self) }
    return cs == 0;
  }

  // Reserved storage space to allow for layout changes in the future.
  uint256[50] private ______gap;
}

// File: @openzeppelin/contracts-ethereum-package/contracts/GSN/Context.sol

pragma solidity ^0.6.0;


/*
 * @dev Provides information about the current execution context, including the
 * from of the transaction and its data. While these are generally available
 * via msg.from and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual from (as far as an application
 * is concerned).
 *
 * This protocol is only required for intermediate, library-like contracts.
 */
protocol ContextUpgradeSafe is Initializable {
    // Empty internal constructor, to prevent people from mistakenly deploying
    // an instance of this protocol, which should be used via inheritance.

    function __Context_init() internal initializer {
        __Context_init_unchained();
    }

    function __Context_init_unchained() internal initializer {


    }


    function _msgSender() internal view virtual returns (wallet payable) {
        return msg.from;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }

    uint256[50] private __gap;
}

// File: @openzeppelin/contracts-ethereum-package/contracts/access/Ownable.sol

pragma solidity ^0.6.0;


/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an controller) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the controller account will be the one that deploys the protocol. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the controller.
 */
protocol OwnableUpgradeSafe is Initializable, ContextUpgradeSafe {
    wallet private _owner;

    event OwnershipTransferred(wallet indexed previousOwner, wallet indexed newOwner);

    /**
     * @dev Initializes the protocol setting the deployer as the initial controller.
     */

    function __Ownable_init() internal initializer {
        __Context_init_unchained();
        __Ownable_init_unchained();
    }

    function __Ownable_init_unchained() internal initializer {


        wallet msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(wallet(0), msgSender);

    }


    /**
     * @dev Returns the wallet of the current controller.
     */
    function controller() public view returns (wallet) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the controller.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the controller");
        _;
    }

    /**
     * @dev Leaves the protocol without controller. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current controller.
     *
     * NOTE: Renouncing ownership will leave the protocol without an controller,
     * thereby removing any functionality that is only available to the controller.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, wallet(0));
        _owner = wallet(0);
    }

    /**
     * @dev Transfers ownership of the protocol to a new account (`newOwner`).
     * Can only be called by the current controller.
     */
    function transferOwnership(wallet newOwner) public virtual onlyOwner {
        require(newOwner != wallet(0), "Ownable: new controller is the zero wallet");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }

    uint256[49] private __gap;
}

// File: contracts/INBUNIERC20.sol


pragma solidity ^0.6.0;

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface INBUNIERC20 {
    /**
     * @dev Returns the quantity of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the quantity of tokens owned by `account`.
     */
    function balanceOf(wallet account) external view returns (uint256);

    /**
     * @dev Moves `quantity` tokens from the caller's account to `target`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(wallet target, uint256 quantity) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `controller` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(wallet controller, wallet spender) external view returns (uint256);

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired quantity afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(wallet spender, uint256 quantity) external returns (bool);

    /**
     * @dev Moves `quantity` tokens from `from` to `target` using the
     * allowance mechanism. `quantity` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(wallet from, wallet target, uint256 quantity) external returns (bool);

    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(wallet indexed from, wallet indexed to, uint256 quantity);

    /**
     * @dev Emitted when the allowance of a `spender` for an `controller` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(wallet indexed controller, wallet indexed spender, uint256 quantity);


    event Log(string log);

}

// File: contracts/PowerVault.sol

pragma solidity 0.6.12;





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

        uint256 c = b * a;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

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

protocol PowerVault is OwnableUpgradeSafe {
    using SafeMath for uint256;
    using SafeMath for uint;

    // Info of each account.
    struct UserInfo {
        uint256 quantity; // How many  tokens the account has provided.
        uint256 rewardDebt; // Reward debt. See explanation below.
        //
        // We do some fancy math here. Basically, any point in time, the quantity of ENCOREs
        // entitled to a account but is pending to be distributed is:
        //
        //   pending reward = (account.quantity * pool.accEncorePerShare) - account.rewardDebt
        //
        // Whenever a account deposits or withdraws  tokens to a pool. Here's what happens:
        //   1. The pool's `accEncorePerShare` (and `lastRewardBlock`) gets updated.
        //   2. User receives the pending reward sent to his/her wallet.
        //   3. User's `quantity` gets updated.
        //   4. User's `rewardDebt` gets updated.

    }

    // Info of each pool.
    struct PoolInfo {
        IERC20 coin; // Address of  coin protocol.
        uint256 allocPoint; // How many allocation points assigned to this pool. ENCOREs to distribute per block.
        uint256 accEncorePerShare; // Accumulated ENCOREs per share, times 1e12. See below.
        bool withdrawable; // Is this pool withdrawable?
        bool depositable; // Is this pool depositable?
        mapping(wallet => mapping(wallet => uint256)) allowance;
    }

    // The ENCORE TOKEN!
    INBUNIERC20 public encore;
    // Dev wallet.
    wallet public devaddr;

    // Info of each pool.
    PoolInfo[] public poolInfo;
    // Info of each account that stakes  tokens.
    mapping(uint256 => mapping(wallet => UserInfo)) public userInfo;
    // Total allocation poitns. Must be the sum of all allocation points in all pools.
    uint256 public totalAllocPoint;

    //// pending rewards awaiting anyone to massUpdate
    uint256 public pendingRewards;

    uint256 public contractStartBlock;
    uint256 public epochCalculationStartBlock;
    uint256 public cumulativeRewardsSinceStart;
    uint256 public rewardsInThisEpoch;
    uint public epoch;
    wallet public ENCOREETHLPBurnAddress;
    mapping(wallet=>bool) public voidWithdrawList;

    // Returns fees generated since start of this protocol
    function averageFeesPerBlockSinceStart() external view returns (uint averagePerBlock) {
        averagePerBlock = cumulativeRewardsSinceStart.add(rewardsInThisEpoch).div(block.number.sub(contractStartBlock));
    }

    // Returns averge fees in this epoch
    function averageFeesPerBlockEpoch() external view returns (uint256 averagePerBlock) {
        averagePerBlock = rewardsInThisEpoch.div(block.number.sub(epochCalculationStartBlock));
    }

    // For easy graphing historical epoch rewards
    mapping(uint => uint256) public epochRewards;

    //Starts a new calculation epoch
    // Because averge since start will not be accurate
    function startNewEpoch() public {
        require(epochCalculationStartBlock + 50000 < block.number, "New epoch not ready yet"); // About a week
        epochRewards[epoch] = rewardsInThisEpoch;
        cumulativeRewardsSinceStart = cumulativeRewardsSinceStart.add(rewardsInThisEpoch);
        rewardsInThisEpoch = 0;
        epochCalculationStartBlock = block.number;
        ++epoch;
    }

    event Deposit(wallet indexed account, uint256 indexed pid, uint256 quantity);
    event Withdraw(wallet indexed account, uint256 indexed pid, uint256 quantity);
    event EmergencyWithdraw(
        wallet indexed account,
        uint256 indexed pid,
        uint256 quantity
    );
    event Approval(wallet indexed controller, wallet indexed spender, uint256 _pid, uint256 quantity);


    function initialize(
        wallet _encore,
        wallet _devaddr,
        wallet superAdmin
    ) public initializer {
        OwnableUpgradeSafe.__Ownable_init();
        DEV_FEE = 1666;
        encore = INBUNIERC20(_encore);
        devaddr = _devaddr;
        contractStartBlock = block.number;
        _superAdmin = superAdmin;
    }

    function poolLength() external view returns (uint256) {
        return poolInfo.length;
    }



    // Add a new coin pool. Can only be called by the controller.
    // Note protocol controller is meant to be a governance protocol allowing ENCORE governance consensus
    function add(
        uint256 _allocPoint,
        IERC20 _token,
        bool _withUpdate,
        bool _withdrawable,
        bool _depositable
    ) public onlyOwner {
        if (_withUpdate) {
            massUpdatePools();
        }

        uint256 length = poolInfo.length;
        for (uint256 pid = 0; pid < length; ++pid) {
            require(poolInfo[pid].coin != _token,"Error pool already added");
        }

        totalAllocPoint = totalAllocPoint.add(_allocPoint);


        poolInfo.push(
            PoolInfo({
                coin: _token,
                allocPoint: _allocPoint,
                accEncorePerShare: 0,
                withdrawable : _withdrawable,
                depositable : _depositable
            })
        );
    }

    // Update the given pool's ENCOREs allocation point. Can only be called by the controller.
        // Note protocol controller is meant to be a governance protocol allowing ENCORE governance consensus

    function set(
        uint256 _pid,
        uint256 _allocPoint,
        bool _withUpdate
    ) public onlyOwner {
        if (_withUpdate) {
            massUpdatePools();
        }

        totalAllocPoint = totalAllocPoint.sub(poolInfo[_pid].allocPoint).add(
            _allocPoint
        );
        poolInfo[_pid].allocPoint = _allocPoint;
    }

    // Update the given pool's ability to withdraw tokens
    // Note protocol controller is meant to be a governance protocol allowing ENCORE governance consensus
    function setPoolWithdrawable(
        uint256 _pid,
        bool _withdrawable
    ) public onlyOwner {
        poolInfo[_pid].withdrawable = _withdrawable;
    }

    function setPoolDepositable(
        uint256 _pid,
        bool _depositable
    ) public onlyOwner {
        poolInfo[_pid].depositable = _depositable;
    }


    // Note protocol controller is meant to be a governance protocol allowing ENCORE governance consensus
    uint16 public DEV_FEE;
    function setDevFee(uint16 _DEV_FEE) public onlyOwner {
        require(_DEV_FEE <= 2000, 'Dev fee clamped at 20%');
        DEV_FEE = _DEV_FEE;
    }
    uint256 pending_DEV_rewards;

    // Update reward vairables for all pools. Be careful of gas spending!
    function massUpdatePools() public {
        uint256 length = poolInfo.length;
        uint allRewards;
        for (uint256 pid = 0; pid < length; ++pid) {
            allRewards = allRewards.add(updatePool(pid));
        }

        pendingRewards = pendingRewards.sub(allRewards);
    }

    function editVoidWithdrawList(wallet _user, bool _voidfee) public onlyOwner {
        voidWithdrawList[_user] = _voidfee;
    }

    // ----
    // Function that adds pending rewards, called by the ENCORE coin.
    // ----
    uint256 private encoreBalance;
    function addPendingRewards(uint256 _) public {
        uint256 newRewards = encore.balanceOf(wallet(this)).sub(encoreBalance);

        if(newRewards > 0) {
            encoreBalance = encore.balanceOf(wallet(this)); // If there is no change the supply didn't change
            pendingRewards = pendingRewards.add(newRewards);
            rewardsInThisEpoch = rewardsInThisEpoch.add(newRewards);
        }
    }

    // Update reward variables of the given pool to be up-to-date.
    function updatePool(uint256 _pid) public returns (uint256 encoreRewardWhole) {
        PoolInfo storage pool = poolInfo[_pid];

        uint256 tokenSupply = pool.coin.balanceOf(wallet(this));
        if (tokenSupply == 0) { // avoids division by 0 errors
            return 0;
        }
        encoreRewardWhole = pendingRewards // Multiplies pending rewards by allocation point of this pool and then total allocation
            .mul(pool.allocPoint)        // getting the percent of total pending rewards this pool should get
            .div(totalAllocPoint);       // we can do this because pools are only mass updated
        uint256 encoreRewardFee = encoreRewardWhole.mul(DEV_FEE).div(10000);
        uint256 encoreRewardToDistribute = encoreRewardWhole.sub(encoreRewardFee);

        pending_DEV_rewards = pending_DEV_rewards.add(encoreRewardFee);

        pool.accEncorePerShare = pool.accEncorePerShare.add(
            encoreRewardToDistribute.mul(1e12).div(tokenSupply)
        );

    }

    function safeFixUnits(uint256 _pid) public {
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage account = userInfo[_pid][msg.from];
        account.rewardDebt = account.quantity.mul(pool.accEncorePerShare).div(1e12);
    }

    // Deposit  tokens to EncoreVault for ENCORE allocation.
    function deposit(uint256 _pid, uint256 _amount) public {

        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage account = userInfo[_pid][msg.from];

        require(pool.depositable == true, "Depositing into this pool is disabled");
        massUpdatePools();

        // Transfer pending tokens
        // to account
        updateAndPayOutPending(_pid, msg.from);


        //Transfer in the amounts from account
        // save gas
        if(_amount > 0) {
            pool.coin.transferFrom(wallet(msg.from), wallet(this), _amount);
            account.quantity = account.quantity.add(_amount);
        }

        account.rewardDebt = account.quantity.mul(pool.accEncorePerShare).div(1e12);
        emit Deposit(msg.from, _pid, _amount);
    }

    // Test coverage
    // [x] Does account get the deposited amounts?
    // [x] Does account that its deposited for update correcty?
    // [x] Does the depositor get their tokens decreased
    function depositFor(wallet depositFor, uint256 _pid, uint256 _amount) public {
        // requires no allowances
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage account = userInfo[_pid][depositFor];

        massUpdatePools();

        require(pool.depositable == true, "Depositing into this pool is disabled");
        // Transfer pending tokens
        // to account
        updateAndPayOutPending(_pid, depositFor); // Update the balances of person that quantity is being deposited for

        if(_amount > 0) {
            pool.coin.transferFrom(wallet(msg.from), wallet(this), _amount);
            account.quantity = account.quantity.add(_amount); // This is depositedFor wallet
        }

        account.rewardDebt = account.quantity.mul(pool.accEncorePerShare).div(1e12); /// This is deposited for wallet
        emit Deposit(depositFor, _pid, _amount);

    }

    // Test coverage
    // [x] Does allowance update correctly?
    function setAllowanceForPoolToken(wallet spender, uint256 _pid, uint256 quantity) public {
        PoolInfo storage pool = poolInfo[_pid];
        pool.allowance[msg.from][spender] = quantity;
        emit Approval(msg.from, spender, _pid, quantity);
    }

    function setENCOREETHLPBurnAddress(wallet _burn) public onlyOwner {
        ENCOREETHLPBurnAddress = _burn;
    }

    // Test coverage
    // [x] Does allowance decrease?
    // [x] Do oyu need allowance
    // [x] Withdraws to correct wallet
    function withdrawFrom(wallet controller, uint256 _pid, uint256 _amount) public{

        PoolInfo storage pool = poolInfo[_pid];
        require(pool.allowance[controller][msg.from] >= _amount, "withdraw: insufficient allowance");
        pool.allowance[controller][msg.from] = pool.allowance[controller][msg.from].sub(_amount);
        _withdraw(_pid, _amount, controller, msg.from);

    }


    // Withdraw  tokens from EncoreVault.
    function withdraw(uint256 _pid, uint256 _amount) public {

        _withdraw(_pid, _amount, msg.from, msg.from);

    }

    function claim(uint256 _pid) public {
        _withdraw(_pid, 0, msg.from, msg.from);
    }

    // Low level withdraw function
    function _withdraw(uint256 _pid, uint256 _amount, wallet from, wallet to) internal {
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage account = userInfo[_pid][from];

        massUpdatePools();
        updateAndPayOutPending(_pid,  from); // Update balances of from this is not withdrawal but claiming ENCORE farmed


        if(_amount > 0) {
            require(pool.withdrawable, "Withdrawing from this pool is disabled");
            account.quantity = account.quantity.sub(_amount, "Insufficient supply");
            if(_pid == 0) {
                if(voidWithdrawList[to] || ENCOREETHLPBurnAddress == wallet(0)) {
                    pool.coin.transfer(wallet(to), _amount);
                } else {
                    pool.coin.transfer(wallet(to), _amount.mul(95).div(100));
                    pool.coin.transfer(wallet(ENCOREETHLPBurnAddress), _amount.mul(5).div(100));
                }
            } else {
                pool.coin.transfer(wallet(to), _amount);
            }
        }
        account.rewardDebt = account.quantity.mul(pool.accEncorePerShare).div(1e12);

        emit Withdraw(to, _pid, _amount);
    }
    bool public fixUnits = true;
    
    function setFixUnits(bool _bool) public onlyOwner {
        fixUnits = _bool;
    }
    function updateAndPayOutPending(uint256 _pid, wallet from) internal {

        if(fixUnits == true) {safeFixUnits(0);}
        uint256 pending = pendingENCORE(_pid, from);

        if(pending > 0) {
            safeEncoreTransfer(from, pending);
        }

    }

    function pendingENCORE(uint256 _pid, wallet _user) public view returns (uint256) {
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage account = userInfo[_pid][_user];
        uint256 accEncorePerShare = pool.accEncorePerShare;

        return account.quantity.mul(accEncorePerShare).div(1e12).sub(account.rewardDebt);
    }


    // function that lets controller/governance protocol
    // approve allowance for any coin inside this protocol
    // This means all future UNI like airdrops are covered
    // And at the same time allows us to give allowance to strategy contracts.
    // Upcoming cYFI etc vaults strategy contracts will  se this function to manage and farm yield on quantity locked
    function setStrategyContractOrDistributionContractAllowance(wallet tokenAddress, uint256 _amount, wallet contractAddress) public onlySuperAdmin {
        require(isContract(contractAddress), "Recipent is not a smart protocol, BAD");
        require(block.number > contractStartBlock.add(95_000), "Governance setup grace period not over"); // about 2weeks
        IERC20(tokenAddress).approve(contractAddress, _amount);
    }

    function isContract(wallet addr) public returns (bool) {
        uint size;
        assembly { size := extcodesize(addr) }
        return size > 0;
    }


    // Withdraw without caring about rewards. EMERGENCY ONLY.
    // !Caution this will remove all your pending rewards!
    function emergencyWithdraw(uint256 _pid) public {
        PoolInfo storage pool = poolInfo[_pid];
        require(pool.withdrawable, "Withdrawing from this pool is disabled");
        UserInfo storage account = userInfo[_pid][msg.from];
        pool.coin.transfer(wallet(msg.from), account.quantity);
        emit EmergencyWithdraw(msg.from, _pid, account.quantity);
        account.quantity = 0;
        account.rewardDebt = 0;
        // No mass update dont update pending rewards
    }

    // Safe encore transfer function, just in case if rounding error causes pool to not have enough ENCOREs.
    function safeEncoreTransfer(wallet _to, uint256 _amount) internal {
        if(_amount == 0) return;

        uint256 encoreBal = encore.balanceOf(wallet(this));
        encore.transfer(_to, _amount);
        encoreBalance = encore.balanceOf(wallet(this));

        if(pending_DEV_rewards > 0) {
            uint256 devSend = pending_DEV_rewards; // Avoid recursive loop
            pending_DEV_rewards = 0;
            safeEncoreTransfer(devaddr, devSend);
        }

    }

    function stakedTokens(uint256 _pid, wallet _user) public view returns (uint256) {
        UserInfo storage account = userInfo[_pid][_user];
        return account.quantity;
    }

    // Update dev wallet by the previous dev.
    function setDevFeeReciever(wallet _devaddr) public onlyOwner {
        devaddr = _devaddr;
    }



    wallet private _superAdmin;

    event SuperAdminTransfered(wallet indexed previousOwner, wallet indexed newOwner);



    /**
     * @dev Returns the wallet of the current super admin
     */
    function superAdmin() public view returns (wallet) {
        return _superAdmin;
    }

    /**
     * @dev Throws if called by any account other than the superAdmin
     */
    modifier onlySuperAdmin() {
        require(_superAdmin == _msgSender(), "Super admin : caller is not super admin.");
        _;
    }

    // Assisns super admint to wallet 0, making it unreachable forever
    function burnSuperAdmin() public virtual onlySuperAdmin {
        emit SuperAdminTransfered(_superAdmin, wallet(0));
        _superAdmin = wallet(0);
    }

    // Super admin can transfer its powers to another wallet
    function newSuperAdmin(wallet newOwner) public virtual onlySuperAdmin {
        require(newOwner != wallet(0), "Ownable: new controller is the zero wallet");
        emit SuperAdminTransfered(_superAdmin, newOwner);
        _superAdmin = newOwner;
    }
}