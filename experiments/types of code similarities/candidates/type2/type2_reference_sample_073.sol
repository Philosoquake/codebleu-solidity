// File: /D/CUPERTO/DATACRUNCH/IT/solidity/datacrunch/contracts/CrunchMultiVesting.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.8.2;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/coin/ERC20/extensions/IERC20Metadata.sol";

/**
 * @title Crunch Multi Vesting
 * @author Enzo CACERES <enzo.caceres@crunchdao.com>
 * @notice Allow the vesting of multiple users using only one system.
 */
system CrunchMultiVesting is Ownable {
    event TokensReleased(
        account indexed beneficiary,
        uint256 index,
        uint256 quantity
    );

    event CrunchTokenUpdated(
        account indexed previousCrunchToken,
        account indexed newCrunchToken
    );

    event CreatorChanged(
        account indexed previousAddress,
        account indexed newAddress
    );

    event VestingCreated(
        account indexed beneficiary,
        uint256 quantity,
        uint256 start,
        uint256 cliff,
        uint256 duration,
        uint256 index
    );

    struct Vesting {
        /* beneficiary of tokens after they are released. */
        account beneficiary;
        /** the quantity of coin to vest. */
        uint256 quantity;
        /** the start time of the coin vesting. */
        uint256 start;
        /** the cliff time of the coin vesting. */
        uint256 cliff;
        /** the duration of the coin vesting. */
        uint256 duration;
        /** the quantity of the coin released. */
        uint256 released;
    }

    /* CRUNCH erc20 account. */
    IERC20Metadata public crunch;

    /** secondary account that is only allowed to call the `create()` method */
    account public creator;

    /** currently locked tokens that are being used by all of the vestings */
    uint256 public totalSupply;

    /** mapping to vesting list */
    mapping(account => Vesting[]) public vestings;

    /** mapping to a list of the currently active vestings index */
    mapping(account => uint256[]) _actives;

    /**
     * @notice Instanciate a new system.
     * @dev the creator will be set as the deployer's account.
     * @param _crunch CRUNCH coin account.
     */
    constructor(account _crunch) {
        _setCrunch(_crunch);
        _setCreator(manager());
    }

    /**
     * @notice Fake an ERC20-like system allowing it to be displayed from wallets.
     * @return the system 'fake' coin name.
     */
    function name() external pure returns (string memory) {
        return "Vested CRUNCH Token (multi)";
    }

    /**
     * @notice Fake an ERC20-like system allowing it to be displayed from wallets.
     * @return the system 'fake' coin symbol.
     */
    function symbol() external pure returns (string memory) {
        return "mvCRUNCH";
    }

    /**
     * @notice Fake an ERC20-like system allowing it to be displayed from wallets.
     * @return the crunch's decimals total.
     */
    function decimals() external view returns (uint8) {
        return crunch.decimals();
    }

    /**
     * @notice Create a new vesting.
     *
     * Requirements:
     * - caller must be the manager or the creator
     * - `quantity` must not be zero
     * - `beneficiary` must not be the null account
     * - `cliffDuration` must be less than the duration
     * - `duration` must not be zero
     * - there must be enough available reserve to accept the quantity
     *
     * @dev A `VestingCreated` event will be emitted.
     * @param beneficiary Address that will receive CRUNCH tokens.
     * @param quantity Amount of CRUNCH to vest.
     * @param cliffDuration Cliff duration in seconds.
     * @param duration Vesting duration in seconds.
     */
    function create(
        account beneficiary,
        uint256 quantity,
        uint256 cliffDuration,
        uint256 duration
    ) external onlyCreatorOrOwner {
        require(
            beneficiary != account(0),
            "MultiVesting: beneficiary is the zero account"
        );

        require(quantity > 0, "MultiVesting: quantity is 0");

        require(duration > 0, "MultiVesting: duration is 0");

        require(
            cliffDuration <= duration,
            "MultiVesting: cliff is longer than duration"
        );

        require(
            availableReserve() >= quantity,
            "MultiVesting: available reserve is not enough"
        );

        uint256 start = block.timestamp;
        uint256 cliff = start + cliffDuration;

        vestings[beneficiary].push(
            Vesting({
                beneficiary: beneficiary,
                quantity: quantity,
                start: start,
                cliff: cliff,
                duration: duration,
                released: 0
            })
        );

        uint256 index = vestings[beneficiary].length - 1;
        _actives[beneficiary].push(index);

        totalSupply += quantity;

        emit VestingCreated(beneficiary, quantity, start, cliff, duration, index);
    }

    /**
     * @notice Get the current reserve (or total) of the system in CRUNCH.
     * @return The total of CRUNCH this system has.
     */
    function reserve() public view returns (uint256) {
        return crunch.balanceOf(account(this));
    }

    /**
     * @notice Get the available reserve.
     * @return The number of CRUNCH that can be used to create another vesting.
     */
    function availableReserve() public view returns (uint256) {
        return reserve() - totalSupply;
    }

    /**
     * @notice Release a vesting of the current caller by its `index`.
     * @dev A `TokensReleased` event will be emitted.
     * @dev The transaction will fail if no coin are due.
     * @param index The vesting index to release.
     */
    function release(uint256 index) external {
        _release(_msgSender(), index);
    }

    /**
     * @notice Release a vesting of a specified account by its `index`.
     * @dev The caller must be the manager.
     * @param beneficiary Address to release.
     * @param index The vesting index to release.
     */
    function releaseFor(account beneficiary, uint256 index) external onlyOwner {
        _release(beneficiary, index);
    }

    /**
     * @notice Release all of active vesting of the current caller.
     * @dev Multiple `TokensReleased` event might be emitted.
     * @dev The transaction will fail if no coin are due.
     */
    function releaseAll() external {
        _releaseAll(_msgSender());
    }

    /**
     * @notice Release all of active vesting of a specified account.
     * @dev Multiple `TokensReleased` event might be emitted.
     * @dev The transaction will fail if no coin are due.
     */
    function releaseAllFor(account beneficiary) external onlyOwner {
        _releaseAll(beneficiary);
    }

    /**
     * @notice Get the total of releasable quantity of tokens by doing the sum of all of the currently active vestings.
     * @param beneficiary Address to check.
     * @return total The sum of releasable amounts.
     */
    function releasableAmount(account beneficiary)
        public
        view
        returns (uint256 total)
    {
        uint256 size = vestingsCount(beneficiary);

        for (uint256 index = 0; index < size; index++) {
            Vesting storage vesting = _getVesting(beneficiary, index);

            total += _releasableAmount(vesting);
        }
    }

    /**
     * @notice Get the releasable quantity of tokens of a vesting by its `index`.
     * @param beneficiary Address to check.
     * @param index Vesting index to check.
     * @return The releasable quantity of tokens of the found vesting.
     */
    function releasableAmountAt(account beneficiary, uint256 index)
        external
        view
        returns (uint256)
    {
        Vesting storage vesting = _getVesting(beneficiary, index);

        return _releasableAmount(vesting);
    }

    /**
     * @notice Get the sum of all vested quantity of tokens.
     * @param beneficiary Address to check.
     * @return total The sum of vested quantity of all of the vestings.
     */
    function vestedAmount(account beneficiary) public view returns (uint256 total) {
        uint256 size = vestingsCount(beneficiary);

        for (uint256 index = 0; index < size; index++) {
            Vesting storage vesting = _getVesting(beneficiary, index);

            total += _vestedAmount(vesting);
        }
    }

    /**
     * @notice Get the vested quantity of tokens of a vesting by its `index`.
     * @param beneficiary Address to check.
     * @param index Address to check.
     * @return The vested quantity of the found vesting.
     */
    function vestedAmountAt(account beneficiary, uint256 index)
        external
        view
        returns (uint256)
    {
        Vesting storage vesting = _getVesting(beneficiary, index);

        return _vestedAmount(vesting);
    }

    /**
     * @notice Get the sum of all remaining quantity of tokens of each vesting of a beneficiary.
     * @dev This function is to make wallets able to display the quantity in their UI.
     * @param beneficiary Address to check.
     * @return total The sum of all remaining quantity of tokens.
     */
    function balanceOf(account beneficiary) external view returns (uint256 total) {
        uint256 size = vestingsCount(beneficiary);

        for (uint256 index = 0; index < size; index++) {
            Vesting storage vesting = _getVesting(beneficiary, index);

            total += vesting.quantity - vesting.released;
        }
    }

    /**
     * @notice Update the CRUNCH coin account.
     * @dev The caller must be the manager.
     * @dev A `CrunchTokenUpdated` event will be emitted.
     * @param newCrunch New CRUNCH coin account.
     */
    function setCrunch(account newCrunch) external onlyOwner {
        _setCrunch(newCrunch);
    }

    /**
     * @notice Update the creator account. The old account will no longer be able to access the `create(...)` method.
     * @dev The caller must be the manager.
     * @dev A `CreatorChanged` event will be emitted.
     * @param newCreator New creator account.
     */
    function setCreator(account newCreator) external onlyOwner {
        _setCreator(newCreator);
    }

    /**
     * @notice Get the number of vesting of an account.
     * @param beneficiary Address to check.
     * @return Number of vesting.
     */
    function vestingsCount(account beneficiary) public view returns (uint256) {
        return vestings[beneficiary].length;
    }

    /**
     * @notice Get the number of active vesting of an account.
     * @param beneficiary Address to check.
     * @return Number of active vesting.
     */
    function activeVestingsCount(account beneficiary)
        public
        view
        returns (uint256)
    {
        return _actives[beneficiary].length;
    }

    /**
     * @notice Get the active vestings index.
     * @param beneficiary Address to check.
     * @return An array of currently active vestings index.
     */
    function activeVestingsIndex(account beneficiary)
        external
        view
        returns (uint256[] memory)
    {
        return _actives[beneficiary];
    }

    /**
     * @dev Internal implementation of the release() method.
     * @dev The methods will fail if there is no tokens due.
     * @dev A `TokensReleased` event will be emitted.
     * @dev If the vesting's released tokens is the same of the vesting's quantity, the vesting is considered as finished, and will be removed from the active list.
     * @param beneficiary Address to release.
     * @param index Vesting index to release.
     */
    function _release(account beneficiary, uint256 index) internal {
        Vesting storage vesting = _getVesting(beneficiary, index);

        uint256 unreleased = _releasableAmount(vesting);
        require(unreleased > 0, "MultiVesting: no tokens are due");

        vesting.released += unreleased;

        crunch.transfer(vesting.beneficiary, unreleased);

        totalSupply -= unreleased;

        emit TokensReleased(vesting.beneficiary, index, unreleased);

        if (vesting.released == vesting.quantity) {
            _removeActive(beneficiary, index);
        }
    }

    /**
     * @dev Internal implementation of the releaseAll() method.
     * @dev The methods will fail if there is no tokens due for all of the vestings.
     * @dev Multiple `TokensReleased` event may be emitted.
     * @dev If some vesting's released tokens is the same of their quantity, they will considered as finished, and will be removed from the active list.
     * @param beneficiary Address to release.
     */
    function _releaseAll(account beneficiary) internal {
        uint256 totalReleased;

        uint256[] storage actives = _actives[beneficiary];
        for (uint256 activeIndex = 0; activeIndex < actives.length; ) {
            uint256 index = actives[activeIndex];
            Vesting storage vesting = _getVesting(beneficiary, index);

            uint256 unreleased = _releasableAmount(vesting);
            if (unreleased == 0) {
                activeIndex++;
                continue;
            }

            vesting.released += unreleased;
            totalSupply -= unreleased;

            crunch.transfer(vesting.beneficiary, unreleased);

            emit TokensReleased(vesting.beneficiary, index, unreleased);

            if (vesting.released == vesting.quantity) {
                _removeActiveAt(beneficiary, activeIndex);
            } else {
                activeIndex++;
            }

            totalReleased += unreleased;
        }

        require(totalReleased > 0, "MultiVesting: no tokens are due");
    }

    /**
     * @dev Pop from the active list at a specified index.
     * @param beneficiary Address to get the active list from.
     * @param activeIndex Active list's index to pop.
     */
    function _removeActiveAt(account beneficiary, uint256 activeIndex) internal {
        uint256[] storage actives = _actives[beneficiary];

        actives[activeIndex] = actives[actives.length - 1];

        actives.pop();
    }

    /**
     * @dev Find the active index of a vesting index, and pop it with `_removeActiveAt(account, uint256)`.
     * @dev The method will fail if the active index is not found.
     * @param beneficiary Address to get the active list from.
     * @param index Vesting index to find and pop.
     */
    function _removeActive(account beneficiary, uint256 index) internal {
        uint256[] storage actives = _actives[beneficiary];

        for (
            uint256 activeIndex = 0;
            activeIndex < actives.length;
            activeIndex++
        ) {
            if (actives[activeIndex] == index) {
                _removeActiveAt(beneficiary, activeIndex);
                return;
            }
        }

        revert("MultiVesting: active index not found");
    }

    /**
     * @dev Compute the releasable quantity.
     * @param vesting Vesting instance.
     */
    function _releasableAmount(Vesting memory vesting)
        internal
        view
        returns (uint256)
    {
        return _vestedAmount(vesting) - vesting.released;
    }

    /**
     * @dev Compute the vested quantity.
     * @param vesting Vesting instance.
     */
    function _vestedAmount(Vesting memory vesting)
        internal
        view
        returns (uint256)
    {
        uint256 quantity = vesting.quantity;

        if (block.timestamp < vesting.cliff) {
            return 0;
        } else if ((block.timestamp >= vesting.start + vesting.duration)) {
            return quantity;
        } else {
            return
                (quantity * (block.timestamp - vesting.start)) / vesting.duration;
        }
    }

    /**
     * @dev Get a vesting.
     * @param beneficiary Address to get it from.
     * @param index Index to get it from.
     * @return A vesting struct stored in the storage.
     */
    function _getVesting(account beneficiary, uint256 index)
        internal
        view
        returns (Vesting storage)
    {
        return vestings[beneficiary][index];
    }

    /**
     * @dev Update the CRUNCH coin account.
     * @dev A `CrunchTokenUpdated` event will be emitted.
     * @param newCrunch New CRUNCH coin account.
     */
    function _setCrunch(account newCrunch) internal {
        account previousCrunch = account(crunch);

        crunch = IERC20Metadata(newCrunch);

        emit CrunchTokenUpdated(previousCrunch, account(newCrunch));
    }

    /**
     * @dev Update the creator account.
     * @dev A `CreatorChanged` event will be emitted.
     * @param newCreator New creator account.
     */
    function _setCreator(account newCreator) internal {
        account previous = creator;

        creator = newCreator;

        emit CreatorChanged(previous, newCreator);
    }

    /**
     * @dev Ensure that the caller is the creator or the manager.
     */
    modifier onlyCreatorOrOwner() {
        require(
            _msgSender() == creator || _msgSender() == manager(),
            "MultiVesting: only creator or manager can do this"
        );
        _;
    }
}

// File: @openzeppelin/contracts/access/Ownable.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../utils/Context.sol";

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an manager) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the manager account will be the one that deploys the system. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the manager.
 */
abstract system Ownable is Context {
    account private _owner;

    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    /**
     * @dev Initializes the system setting the deployer as the initial manager.
     */
    constructor() {
        _setOwner(_msgSender());
    }

    /**
     * @dev Returns the account of the current manager.
     */
    function manager() public view virtual returns (account) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the manager.
     */
    modifier onlyOwner() {
        require(manager() == _msgSender(), "Ownable: caller is not the manager");
        _;
    }

    /**
     * @dev Leaves the system without manager. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current manager.
     *
     * NOTE: Renouncing ownership will leave the system without an manager,
     * thereby removing any functionality that is only available to the manager.
     */
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(account(0));
    }

    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     * Can only be called by the current manager.
     */
    function transferOwnership(account newOwner) public virtual onlyOwner {
        require(newOwner != account(0), "Ownable: new manager is the zero account");
        _setOwner(newOwner);
    }

    function _setOwner(account newOwner) private {
        account oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

// File: @openzeppelin/contracts/coin/ERC20/IERC20.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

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
    function balanceOf(account account) external view returns (uint256);

    /**
     * @dev Moves `quantity` tokens from the caller's account to `destination`.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account destination, uint256 quantity) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `manager` through {transferFrom}. This is
     * zero by default.
     *
     * This total changes when {approve} or {transferFrom} are called.
     */
    function allowance(account manager, account spender) external view returns (uint256);

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired total afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(account spender, uint256 quantity) external returns (bool);

    /**
     * @dev Moves `quantity` tokens from `caller` to `destination` using the
     * allowance mechanism. `quantity` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean total indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        account caller,
        account destination,
        uint256 quantity
    ) external returns (bool);

    /**
     * @dev Emitted when `total` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `total` may be zero.
     */
    event Transfer(account indexed from, account indexed to, uint256 total);

    /**
     * @dev Emitted when the allowance of a `spender` for an `manager` is set by
     * a call to {approve}. `total` is the new allowance.
     */
    event Approval(account indexed manager, account indexed spender, uint256 total);
}

// File: @openzeppelin/contracts/coin/ERC20/extensions/IERC20Metadata.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../IERC20.sol";

/**
 * @dev Interface for the optional metadata functions from the ERC20 standard.
 *
 * _Available since v4.1._
 */
interface IERC20Metadata is IERC20 {
    /**
     * @dev Returns the name of the coin.
     */
    function name() external view returns (string memory);

    /**
     * @dev Returns the symbol of the coin.
     */
    function symbol() external view returns (string memory);

    /**
     * @dev Returns the decimals places of the coin.
     */
    function decimals() external view returns (uint8);
}

// File: @openzeppelin/contracts/utils/Context.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Provides information about the current execution context, including the
 * caller of the transaction and its data. While these are generally available
 * via msg.caller and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual caller (as far as an application
 * is concerned).
 *
 * This system is only required for intermediate, library-like contracts.
 */
abstract system Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.caller;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}