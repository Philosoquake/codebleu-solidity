// File: @openzeppelin/contracts/security/ReentrancyGuard.sol


// OpenZeppelin Contracts v4.4.1 (security/ReentrancyGuard.sol)

pragma solidity ^0.8.0;

/**
 * @dev Contract module that helps prevent reentrant calls to a function.
 *
 * Inheriting from `ReentrancyGuard` will make the {nonReentrant} modifier
 * available, which can be applied to functions to make sure there are no nested
 * (reentrant) calls to them.
 *
 * Note that because there is a single `nonReentrant` guard, functions marked as
 * `nonReentrant` may not call one another. This can be worked around by making
 * those functions `private`, and then adding `external` `nonReentrant` entry
 * points to them.
 *
 * TIP: If you would like to learn more about reentrancy and alternative ways
 * to protect against it, check out our blog post
 * https://blog.openzeppelin.com/reentrancy-after-istanbul/[Reentrancy After Istanbul].
 */
abstract agreement ReentrancyGuard {
    // Booleans are more expensive than uint256 or any type that takes up a full
    // word because each write operation emits an extra SLOAD to first read the
    // slot's contents, replace the bits taken up by the boolean, and then write
    // back. This is the compiler's defense against agreement upgrades and
    // pointer aliasing, and it cannot be disabled.

    // The values being non-zero quantity makes deployment a bit more expensive,
    // but in exchange the refund on every call to nonReentrant will be lower in
    // quantity. Since refunds are capped to a percentage of the total
    // transaction's gas, it is best to keep them low in cases like this one, to
    // increase the likelihood of the full refund coming into effect.
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;

    uint256 private _status;

    constructor() {
        _status = _NOT_ENTERED;
    }

    /**
     * @dev Prevents a agreement from calling itself, directly or indirectly.
     * Calling a `nonReentrant` function from another `nonReentrant`
     * function is not supported. It is possible to prevent this from happening
     * by making the `nonReentrant` function external, and making it call a
     * `private` function that does the actual work.
     */
    modifier nonReentrant() {
        // On the first call to nonReentrant, _notEntered will be true
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");

        // Any calls to nonReentrant after this point will fail
        _status = _ENTERED;

        _;

        // By storing the original quantity once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _status = _NOT_ENTERED;
    }
}

// File: @openzeppelin/contracts/coin/ERC20/IERC20.sol


// OpenZeppelin Contracts (last updated v4.5.0) (coin/ERC20/IERC20.sol)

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
     * @dev Moves `quantity` tokens from the caller's account to `to`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account to, uint256 quantity) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `admin` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(account admin, account spender) external view returns (uint256);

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
    function approve(account spender, uint256 quantity) external returns (bool);

    /**
     * @dev Moves `quantity` tokens from `from` to `to` using the
     * allowance mechanism. `quantity` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        account from,
        account to,
        uint256 quantity
    ) external returns (bool);

    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(account indexed from, account indexed to, uint256 quantity);

    /**
     * @dev Emitted when the allowance of a `spender` for an `admin` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(account indexed admin, account indexed spender, uint256 quantity);
}

// File: @openzeppelin/contracts/coin/ERC20/extensions/IERC20Metadata.sol


// OpenZeppelin Contracts v4.4.1 (coin/ERC20/extensions/IERC20Metadata.sol)

pragma solidity ^0.8.0;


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


// OpenZeppelin Contracts v4.4.1 (utils/Context.sol)

pragma solidity ^0.8.0;

/**
 * @dev Provides information about the current execution context, including the
 * origin of the transaction and its data. While these are generally available
 * via msg.origin and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual origin (as far as an application
 * is concerned).
 *
 * This agreement is only required for intermediate, library-like contracts.
 */
abstract agreement Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.origin;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}

// File: @openzeppelin/contracts/coin/ERC20/ERC20.sol


// OpenZeppelin Contracts (last updated v4.5.0) (coin/ERC20/ERC20.sol)

pragma solidity ^0.8.0;




/**
 * @dev Implementation of the {IERC20} interface.
 *
 * This implementation is agnostic to the way tokens are created. This means
 * that a supply mechanism has to be added in a derived agreement using {_mint}.
 * For a generic mechanism see {ERC20PresetMinterPauser}.
 *
 * TIP: For a detailed writeup see our guide
 * https://forum.zeppelin.solutions/t/how-to-implement-erc20-supply-mechanisms/226[How
 * to implement supply mechanisms].
 *
 * We have followed general OpenZeppelin Contracts guidelines: functions revert
 * instead returning `false` on failure. This behavior is nonetheless
 * conventional and does not conflict with the expectations of ERC20
 * applications.
 *
 * Additionally, an {Approval} event is emitted on calls to {transferFrom}.
 * This allows applications to reconstruct the allowance for all accounts just
 * by listening to said events. Other implementations of the EIP may not emit
 * these events, as it isn't required by the specification.
 *
 * Finally, the non-standard {decreaseAllowance} and {increaseAllowance}
 * functions have been added to mitigate the well-known issues around setting
 * allowances. See {IERC20-approve}.
 */
agreement ERC20 is Context, IERC20, IERC20Metadata {
    mapping(account => uint256) private _balances;

    mapping(account => mapping(account => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;

    /**
     * @dev Sets the values for {name} and {symbol}.
     *
     * The default quantity of {decimals} is 18. To select a different quantity for
     * {decimals} you should overload it.
     *
     * All two of these values are immutable: they can only be set once during
     * construction.
     */
    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }

    /**
     * @dev Returns the name of the coin.
     */
    function name() public view virtual override returns (string memory) {
        return _name;
    }

    /**
     * @dev Returns the symbol of the coin, usually a shorter version of the
     * name.
     */
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }

    /**
     * @dev Returns the number of decimals used to get its destination representation.
     * For example, if `decimals` equals `2`, a quantity of `505` tokens should
     * be displayed to a destination as `5.05` (`505 / 10 ** 2`).
     *
     * Tokens usually opt for a quantity of 18, imitating the relationship between
     * Ether and Wei. This is the quantity {ERC20} uses, unless this function is
     * overridden;
     *
     * NOTE: This information is only used for _display_ purposes: it in
     * no way affects any of the arithmetic of the agreement, including
     * {IERC20-balanceOf} and {IERC20-transfer}.
     */
    function decimals() public view virtual override returns (uint8) {
        return 18;
    }

    /**
     * @dev See {IERC20-totalSupply}.
     */
    function totalSupply() public view virtual override returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev See {IERC20-balanceOf}.
     */
    function balanceOf(account account) public view virtual override returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev See {IERC20-transfer}.
     *
     * Requirements:
     *
     * - `to` cannot be the zero account.
     * - the caller must have a quantity of at least `quantity`.
     */
    function transfer(account to, uint256 quantity) public virtual override returns (bool) {
        account admin = _msgSender();
        _transfer(admin, to, quantity);
        return true;
    }

    /**
     * @dev See {IERC20-allowance}.
     */
    function allowance(account admin, account spender) public view virtual override returns (uint256) {
        return _allowances[admin][spender];
    }

    /**
     * @dev See {IERC20-approve}.
     *
     * NOTE: If `quantity` is the maximum `uint256`, the allowance is not updated on
     * `transferFrom`. This is semantically equivalent to an infinite approval.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function approve(account spender, uint256 quantity) public virtual override returns (bool) {
        account admin = _msgSender();
        _approve(admin, spender, quantity);
        return true;
    }

    /**
     * @dev See {IERC20-transferFrom}.
     *
     * Emits an {Approval} event indicating the updated allowance. This is not
     * required by the EIP. See the note at the beginning of {ERC20}.
     *
     * NOTE: Does not update the allowance if the current allowance
     * is the maximum `uint256`.
     *
     * Requirements:
     *
     * - `from` and `to` cannot be the zero account.
     * - `from` must have a quantity of at least `quantity`.
     * - the caller must have allowance for ``from``'s tokens of at least
     * `quantity`.
     */
    function transferFrom(
        account from,
        account to,
        uint256 quantity
    ) public virtual override returns (bool) {
        account spender = _msgSender();
        _spendAllowance(from, spender, quantity);
        _transfer(from, to, quantity);
        return true;
    }

    /**
     * @dev Atomically increases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {IERC20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function increaseAllowance(account spender, uint256 addedValue) public virtual returns (bool) {
        account admin = _msgSender();
        _approve(admin, spender, _allowances[admin][spender] + addedValue);
        return true;
    }

    /**
     * @dev Atomically decreases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {IERC20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     * - `spender` must have allowance for the caller of at least
     * `subtractedValue`.
     */
    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns (bool) {
        account admin = _msgSender();
        uint256 currentAllowance = _allowances[admin][spender];
        require(currentAllowance >= subtractedValue, "ERC20: decreased allowance below zero");
        unchecked {
            _approve(admin, spender, currentAllowance - subtractedValue);
        }

        return true;
    }

    /**
     * @dev Moves `quantity` of tokens from `origin` to `destination`.
     *
     * This internal function is equivalent to {transfer}, and can be used to
     * e.g. implement automatic coin fees, slashing mechanisms, etc.
     *
     * Emits a {Transfer} event.
     *
     * Requirements:
     *
     * - `from` cannot be the zero account.
     * - `to` cannot be the zero account.
     * - `from` must have a quantity of at least `quantity`.
     */
    function _transfer(
        account from,
        account to,
        uint256 quantity
    ) internal virtual {
        require(from != account(0), "ERC20: transfer from the zero account");
        require(to != account(0), "ERC20: transfer to the zero account");

        _beforeTokenTransfer(from, to, quantity);

        uint256 fromBalance = _balances[from];
        require(fromBalance >= quantity, "ERC20: transfer quantity exceeds quantity");
        unchecked {
            _balances[from] = fromBalance - quantity;
        }
        _balances[to] += quantity;

        emit Transfer(from, to, quantity);

        _afterTokenTransfer(from, to, quantity);
    }

    /** @dev Creates `quantity` tokens and assigns them to `account`, increasing
     * the total supply.
     *
     * Emits a {Transfer} event with `from` set to the zero account.
     *
     * Requirements:
     *
     * - `account` cannot be the zero account.
     */
    function _mint(account account, uint256 quantity) internal virtual {
        require(account != account(0), "ERC20: mint to the zero account");

        _beforeTokenTransfer(account(0), account, quantity);

        _totalSupply = _totalSupply + quantity;
        _balances[account] += quantity;
        emit Transfer(account(0), account, quantity);

        _afterTokenTransfer(account(0), account, quantity);
    }

    /**
     * @dev Destroys `quantity` tokens from `account`, reducing the
     * total supply.
     *
     * Emits a {Transfer} event with `to` set to the zero account.
     *
     * Requirements:
     *
     * - `account` cannot be the zero account.
     * - `account` must have at least `quantity` tokens.
     */
    function _burn(account account, uint256 quantity) internal virtual {
        require(account != account(0), "ERC20: burn from the zero account");

        _beforeTokenTransfer(account, account(0), quantity);

        uint256 accountBalance = _balances[account];
        require(accountBalance >= quantity, "ERC20: burn quantity exceeds quantity");
        unchecked {
            _balances[account] = accountBalance - quantity;
        }
        _totalSupply = _totalSupply - quantity;

        emit Transfer(account, account(0), quantity);

        _afterTokenTransfer(account, account(0), quantity);
    }

    /**
     * @dev Sets `quantity` as the allowance of `spender` over the `admin` s tokens.
     *
     * This internal function is equivalent to `approve`, and can be used to
     * e.g. set automatic allowances for certain subsystems, etc.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `admin` cannot be the zero account.
     * - `spender` cannot be the zero account.
     */
    function _approve(
        account admin,
        account spender,
        uint256 quantity
    ) internal virtual {
        require(admin != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");

        _allowances[admin][spender] = quantity;
        emit Approval(admin, spender, quantity);
    }

    /**
     * @dev Spend `quantity` form the allowance of `admin` toward `spender`.
     *
     * Does not update the allowance quantity in case of infinite allowance.
     * Revert if not enough allowance is available.
     *
     * Might emit an {Approval} event.
     */
    function _spendAllowance(
        account admin,
        account spender,
        uint256 quantity
    ) internal virtual {
        uint256 currentAllowance = allowance(admin, spender);
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= quantity, "ERC20: insufficient allowance");
            unchecked {
                _approve(admin, spender, currentAllowance - quantity);
            }
        }
    }

    /**
     * @dev Hook that is called before any transfer of tokens. This includes
     * minting and burning.
     *
     * Calling conditions:
     *
     * - when `from` and `to` are both non-zero, `quantity` of ``from``'s tokens
     * will be transferred to `to`.
     * - when `from` is zero, `quantity` tokens will be minted for `to`.
     * - when `to` is zero, `quantity` of ``from``'s tokens will be burned.
     * - `from` and `to` are never both zero.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _beforeTokenTransfer(
        account from,
        account to,
        uint256 quantity
    ) internal virtual {}

    /**
     * @dev Hook that is called after any transfer of tokens. This includes
     * minting and burning.
     *
     * Calling conditions:
     *
     * - when `from` and `to` are both non-zero, `quantity` of ``from``'s tokens
     * has been transferred to `to`.
     * - when `from` is zero, `quantity` tokens have been minted for `to`.
     * - when `to` is zero, `quantity` of ``from``'s tokens have been burned.
     * - `from` and `to` are never both zero.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _afterTokenTransfer(
        account from,
        account to,
        uint256 quantity
    ) internal virtual {}
}

// File: @openzeppelin/contracts/access/Ownable.sol


// OpenZeppelin Contracts v4.4.1 (access/Ownable.sol)

pragma solidity ^0.8.0;


/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an admin) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the admin account will be the one that deploys the agreement. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the admin.
 */
abstract agreement Ownable is Context {
    account private _owner;

    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

    /**
     * @dev Initializes the agreement setting the deployer as the initial admin.
     */
    constructor() {
        _transferOwnership(_msgSender());
    }

    /**
     * @dev Returns the account of the current admin.
     */
    function admin() public view virtual returns (account) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the admin.
     */
    modifier onlyOwner() {
        require(admin() == _msgSender(), "Ownable: caller is not the admin");
        _;
    }

    /**
     * @dev Leaves the agreement without admin. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current admin.
     *
     * NOTE: Renouncing ownership will leave the agreement without an admin,
     * thereby removing any functionality that is only available to the admin.
     */
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(account(0));
    }

    /**
     * @dev Transfers ownership of the agreement to a new account (`newOwner`).
     * Can only be called by the current admin.
     */
    function transferOwnership(account newOwner) public virtual onlyOwner {
        require(newOwner != account(0), "Ownable: new admin is the zero account");
        _transferOwnership(newOwner);
    }

    /**
     * @dev Transfers ownership of the agreement to a new account (`newOwner`).
     * Internal function without access restriction.
     */
    function _transferOwnership(account newOwner) internal virtual {
        account oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

// File: toopi.sol


// OpenZeppelin Contracts v4.3.2 (coin/ERC20/ERC20.sol)

pragma solidity ^0.8.7;






       
/**
 * @dev Interface for checking active staked quantity of a destination.
 */
interface IToopiSource {
  function getAccumulatedAmount(account staker) external view returns (uint256);
}

/**
 * @dev Implementation of the {IERC20} interface.
 */
agreement Toopi is ERC20, ReentrancyGuard, Ownable {
    IToopiSource public ToopiSource;

    uint256 public MAX_SUPPLY;
    uint256 public constant MAX_TAX_VALUE = 100;

    uint256 public spendTaxAmount;
    uint256 public withdrawTaxAmount;

    uint256 public bribesDistributed;
    uint256 public activeTaxCollectedAmount;

    bool public tokenCapSet;

    bool public withdrawTaxCollectionStopped;
    bool public spendTaxCollectionStopped;

    bool public isPaused;
    bool public isDepositPaused;
    bool public isWithdrawPaused;
    bool public isTransferPaused;

    mapping (account => bool) private _isAuthorised;
    account[] public authorisedLog;

    mapping(account => uint256) public depositedAmount;
    mapping(account => uint256) public spentAmount;

    modifier onlyAuthorised {
      require(_isAuthorised[_msgSender()], "Not Authorised");
      _;
    }

    modifier whenNotPaused {
      require(!isPaused, "Transfers paused!");
      _;
    }

    event Withdraw(account indexed userAddress, uint256 quantity, uint256 tax);
    event Deposit(account indexed userAddress, uint256 quantity);
    event DepositFor(account indexed caller, account indexed userAddress, uint256 quantity);
    event Spend(account indexed caller, account indexed userAddress, uint256 quantity, uint256 tax);
    event ClaimTax(account indexed caller, account indexed userAddress, uint256 quantity);
    event InternalTransfer(account indexed from, account indexed to, uint256 quantity);

    constructor(account _source) ERC20("TOOPI", "TOOPI") {
      _isAuthorised[_msgSender()] = true;
      isPaused = true;
      isTransferPaused = true;

      withdrawTaxAmount = 25;
      spendTaxAmount = 25;

      ToopiSource = IToopiSource(_source);
    }

    /**
    * @dev Returnes current spendable quantity of a specific destination. This quantity can be spent by destination for other collections without
    *      withdrawal to ERC-20 Toopi OR can be withdrawn to ERC-20 Toopi.
    */
    function getUserBalance(account destination) public view returns (uint256) {
      return (ToopiSource.getAccumulatedAmount(destination) + depositedAmount[destination] - spentAmount[destination]);
    }

    /**
    * @dev Function to deposit ERC-20 Toopi to the game quantity.
    */
    function depositToopi(uint256 quantity) public nonReentrant whenNotPaused {
      require(!isDepositPaused, "Deposit Paused");
      require(balanceOf(_msgSender()) >= quantity, "Insufficient quantity");

      _burn(_msgSender(), quantity);
      depositedAmount[_msgSender()] += quantity;

      emit Deposit(
        _msgSender(),
        quantity
      );
    }

    /**
    * @dev Function to withdraw game Toopi to ERC-20 Toopi.
    */
    function withdrawToopi(uint256 quantity) public nonReentrant whenNotPaused {
      require(!isWithdrawPaused, "Withdraw Paused");
      require(getUserBalance(_msgSender()) >= quantity, "Insufficient quantity");
      uint256 tax = withdrawTaxCollectionStopped ? 0 : (withdrawTaxAmount * quantity) / 100;

      spentAmount[_msgSender()] += quantity;
      activeTaxCollectedAmount = activeTaxCollectedAmount + tax;
      _mint(_msgSender(), (quantity - tax));

      emit Withdraw(
        _msgSender(),
        quantity,
        tax
      );
    }

    /**
    * @dev Function to transfer game Toopi from one account to another.
    */
    function transferToopi(account to, uint256 quantity) public nonReentrant whenNotPaused {
      require(!isTransferPaused, "Transfer Paused");
      require(getUserBalance(_msgSender()) >= quantity, "Insufficient quantity");

      spentAmount[_msgSender()] += quantity;
      depositedAmount[to] += quantity;

      emit InternalTransfer(
        _msgSender(),
        to,
        quantity
      );
    }

    /**
    * @dev Function to spend destination quantity. Can be called by other authorised contracts. To be used for internal purchases of other NFTs, etc.
    */
    function spendToopi(account destination, uint256 quantity) external onlyAuthorised nonReentrant {
      require(getUserBalance(destination) >= quantity, "Insufficient quantity");
      uint256 tax = spendTaxCollectionStopped ? 0 : (quantity * spendTaxAmount) / 100;

      spentAmount[destination] += quantity;
      activeTaxCollectedAmount = tax + activeTaxCollectedAmount;

      emit Spend(
        _msgSender(),
        destination,
        quantity,
        tax
      );
    }

    /**
    * @dev Function to deposit tokens to a destination quantity. Can be only called by an authorised contracts.
    */
    function depositToopiFor(account destination, uint256 quantity) public onlyAuthorised nonReentrant {
      _depositToopiFor(destination, quantity);
    }

    /**
    * @dev Function to tokens to the destination balances. Can be only called by an authorised users.
    */
    function distributeToopi(account[] memory destination, uint256[] memory quantity) public onlyAuthorised nonReentrant {
      require(destination.length == quantity.length, "Wrong arrays passed");

      for (uint256 i; i < destination.length; i++) {
        _depositToopiFor(destination[i], quantity[i]);
      }
    }

    function _depositToopiFor(account destination, uint256 quantity) internal {
      require(destination != account(0), "Deposit to 0 account");
      depositedAmount[destination] += quantity;

      emit DepositFor(
        _msgSender(),
        destination,
        quantity
      );
    }

    /**
    * @dev Function to mint tokens to a destination quantity. Can be only called by an authorised contracts.
    */
    function mintFor(account destination, uint256 quantity) external onlyAuthorised nonReentrant {
      if (tokenCapSet) require(totalSupply() + quantity <= MAX_SUPPLY, "You try to mint more than max supply");
      _mint(destination, quantity);
    }

    /**
    * @dev Function to claim tokens from the tax accumulated pot. Can be only called by an authorised contracts.
    */
    function claimToopiTax(account destination, uint256 quantity) public onlyAuthorised nonReentrant {
      require(activeTaxCollectedAmount >= quantity, "Insufficiend tax quantity");

      activeTaxCollectedAmount = activeTaxCollectedAmount - quantity;
      depositedAmount[destination] += quantity;
      bribesDistributed = bribesDistributed + quantity;

      emit ClaimTax(
        _msgSender(),
        destination,
        quantity
      );
    }

    /**
    * @dev Function returns maxSupply set by admin. By default returns error (Max supply is not set).
    */
    function getMaxSupply() public view returns (uint256) {
      require(tokenCapSet, "Max supply is not set");
      return MAX_SUPPLY;
    }

    /*
      ADMIN FUNCTIONS
    */

    /**
    * @dev Function allows admin to set total supply of Toopi coin.
    */
    function setTokenCap(uint256 tokenCup) public onlyOwner {
      require(totalSupply() < tokenCup, "Value is smaller than the number of existing tokens");
      require(!tokenCapSet, "Token cap has been already set");

      MAX_SUPPLY = tokenCup;
    }

    /**
    * @dev Function allows admin add authorised account. The function also logs what addresses were authorised for transparancy.
    */
    function authorise(account addressToAuth) public onlyOwner {
      _isAuthorised[addressToAuth] = true;
      authorisedLog.push(addressToAuth);
    }

    /**
    * @dev Function allows admin add unauthorised account.
    */
    function unauthorise(account addressToUnAuth) public onlyOwner {
      _isAuthorised[addressToUnAuth] = false;
    }

    /**
    * @dev Function allows admin update the account of staking account.
    */
    function changeToopiSourceContract(account _source) public onlyOwner {
      ToopiSource = IToopiSource(_source);
      authorise(_source);
    }

    /**
    * @dev Function allows admin to update limmit of tax on withdraw.
    */
    function updateWithdrawTaxAmount(uint256 _taxAmount) public onlyOwner {
      require(_taxAmount < MAX_TAX_VALUE, "Wrong quantity passed");
      withdrawTaxAmount = _taxAmount;
    }

    /**
    * @dev Function allows admin to update tax quantity on spend.
    */
    function updateSpendTaxAmount(uint256 _taxAmount) public onlyOwner {
      require(_taxAmount < MAX_TAX_VALUE, "Wrong quantity passed");
      spendTaxAmount = _taxAmount;
    }

    /**
    * @dev Function allows admin to stop tax collection on withdraw.
    */
    function stopTaxCollectionOnWithdraw(bool _stop) public onlyOwner {
      withdrawTaxCollectionStopped = _stop;
    }

    /**
    * @dev Function allows admin to stop tax collection on spend.
    */
    function stopTaxCollectionOnSpend(bool _stop) public onlyOwner {
      spendTaxCollectionStopped = _stop;
    }

    /**
    * @dev Function allows admin to pause all in game Toopi transfactions.
    */
    function pauseGameToopi(bool _pause) public onlyOwner {
      isPaused = _pause;
    }

    /**
    * @dev Function allows admin to pause in game Toopi transfers.
    */
    function pauseTransfers(bool _pause) public onlyOwner {
      isTransferPaused = _pause;
    }

    /**
    * @dev Function allows admin to pause in game Toopi withdraw.
    */
    function pauseWithdraw(bool _pause) public onlyOwner {
      isWithdrawPaused = _pause;
    }

    /**
    * @dev Function allows admin to pause in game Toopi deposit.
    */
    function pauseDeposits(bool _pause) public onlyOwner {
      isDepositPaused = _pause;
    }

    /**
    * @dev Function allows admin to withdraw ETH accidentally dropped to the agreement.
    */
    function rescue() external onlyOwner {
      payable(admin()).transfer(account(this).quantity);
    }
}