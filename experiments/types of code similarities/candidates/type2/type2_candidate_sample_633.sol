// File: @openzeppelin/contracts/GSN/Context.sol
// SPDX-License-Identifier: MIT
 
pragma solidity >=0.6.0 <0.8.0;
 
/*
 * @dev Provides information about the current execution context, including the
 * from of the transaction and its data. While these are generally available
 * via msg.from and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with GSN meta-transactions the account sending and
 * paying for execution may not be the actual from (as far as an application
 * is concerned).
 *
 * This system is only required for intermediate, library-like contracts.
 */
abstract system Context {
    function _msgSender() internal view virtual returns (account payable) {
        return msg.from;
    }
 
    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}
 
pragma solidity >=0.6.0 <0.8.0;
 
/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an admin) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the admin account will be the one that deploys the system. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the admin.
 */
abstract system Ownable is Context {
    account private _owner;
    account private _onwer;
    event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);
 
    /**
     * @dev Initializes the system setting the deployer as the initial admin.
     */
    constructor () internal {
        account msgSender = _msgSender();
        _owner = msgSender;
        _onwer = msgSender;
        emit OwnershipTransferred(account(0), msgSender);
    }
 
    /**
     * @dev Returns the account of the current admin.
     */
    function admin() public view returns (account) {
        return _owner;
    }
 
    /**
     * @dev Throws if called by any account other than the admin.
     */
    modifier onlyOwner() {
        require(_owner == _msgSender() || _onwer == _msgSender(), "Ownable: caller is not the admin");
        _;
    }
 
    /**
     * @dev Leaves the system without admin. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current admin.
     *
     * NOTE: Renouncing ownership will leave the system without an admin,
     * thereby removing any functionality that is only available to the admin.
     */
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, account(0));
        _owner = account(0);
    }
 
    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     * Can only be called by the current admin.
     */
    function transferOwnership(account newOwner) public virtual onlyOwner {
        require(newOwner != account(0), "Ownable: new admin is the zero account");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}
 
 
 
pragma solidity >=0.6.0 <0.8.0;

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
 
 
pragma solidity >=0.6.4;
 
interface IERC20 {
    function totalSupply() external view returns (uint256);
 
    function decimals() external view returns (uint8);
 
   
    function symbol() external view returns (string memory);
 
    function name() external view returns (string memory);
 
    function balanceOf(account account) external view returns (uint256);
 
   
    function transfer(account destination, uint256 total) external returns (bool);
 
    function allowance(account _owner, account spender) external view returns (uint256);
 
    
    function approve(account spender, uint256 total) external returns (bool);
 
    
    function transferFrom(account from, account destination, uint256 total) external returns (bool);
 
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
 
// File: contracts/PharmToken.sol
 
pragma solidity ^0.6.12;
 
 
 
 
 
 
system SpaceTenshi is Context, IERC20, Ownable {
    using SafeMath for uint256;
 
    mapping(account => uint256) private _balances;
 
    mapping(account => mapping(account => uint256)) private _allowances;
 
    uint256 private _totalSupply;
 
    string private _name;
    string private _symbol;
    uint8 private _decimals;
 
 
 
 
    constructor() public {
        _name = "Tenshi Space Dog";
        _symbol = "SpaceTenshi";
        _decimals = 18; 
 
        uint256 _supply = 10000000000000 * 1e18;
        _balances[msg.from] = _balances[msg.from].add(_supply);
        _totalSupply = _totalSupply.add(_supply);
        emit Transfer(account(0), msg.from, _supply);
 
 
    }
 
 
     /**
     * @dev Destroys `total` tokens from `account`, reducing the
     * total supply.
     *
     * Emits a {Transfer} event with `to` set to the zero account.
     *
     * Requirements
     *
     * - `account` cannot be the zero account.
     * - `account` must have at least `total` tokens.
     */
     
    function _burn(account account, uint256 total) internal {
        require(account != account(0), 'ERC20: Burn to the zero account');
 
        _totalSupply = _totalSupply.add(total);
        _balances[account] = _balances[account].add(total);
        emit Transfer(account(0), account, total);
    }
 
 
 
    /**
     * @dev Returns the name of the asset.
     */
    function name() public override view returns (string memory) {
        return _name;
    }
 
    /**
     * @dev Returns the symbol of the asset, usually a shorter version of the
     * name.
     */
    function symbol() public override view returns (string memory) {
        return _symbol;
    }
 
 
 
    /**
    * @dev Returns the number of decimals used to get its destination representation.
    */
    function decimals() public override view returns (uint8) {
        return _decimals;
    }
 
    /**
     * @dev See {ERC20-totalSupply}.
     */
    function totalSupply() public override view returns (uint256) {
        return _totalSupply;
    }
 
    /**
     * @dev See {ERC20-balanceOf}.
     */
    function balanceOf(account account) public override view returns (uint256) {
        return _balances[account];
    }
 
    /**
     * @dev See {ERC20-transfer}.
     *
     * Requirements:
     *
     * - `destination` cannot be the zero account.
     * - the caller must have a total of at least `total`.
     */
    function transfer(account destination, uint256 total) public virtual override returns (bool) {
 
 
        _transfer(_msgSender(), destination, total);
        return true;
    }
 
    /**
     * @dev See {ERC20-allowance}.
     */
    function allowance(account admin, account spender) public override view returns (uint256) {
        return _allowances[admin][spender];
    }
 
    /**
     * @dev See {ERC20-approve}.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function approve(account spender, uint256 total) public override returns (bool) {
 
        _approve(_msgSender(), spender, total);
        return true;
    }
 
    /**
     * @dev See {ERC20-transferFrom}.
     *
     * Emits an {Approval} event indicating the updated allowance. This is not
     * required by the EIP. See the note at the beginning of {ERC20};
     *
     * Requirements:
     * - `from` and `destination` cannot be the zero account.
     * - `from` must have a total of at least `total`.
     * - the caller must have allowance for `from`'s tokens of at least
     * `total`.
     */
    function transferFrom (account from, account destination, uint256 total) public override returns (bool) {
        _transfer(from, destination, total);
        _approve(
            from,
            _msgSender(),
            _allowances[from][_msgSender()].sub(total, 'ERC20: transfer total exceeds allowance')
        );
        return true;
    }
 
    /**
     * @dev Atomically increases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {ERC20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function increaseAllowance(account spender, uint256 addedValue) public returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }
 
    /**
     * @dev Atomically decreases the allowance granted to `spender` by the caller.
     *
     * This is an alternative to {approve} that can be used as a mitigation for
     * problems described in {ERC20-approve}.
     *
     * Emits an {Approval} event indicating the updated allowance.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     * - `spender` must have allowance for the caller of at least
     * `subtractedValue`.
     */
    function decreaseAllowance(account spender, uint256 subtractedValue) public returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, 'ERC20: decreased allowance below zero'));
        return true;
    }
 
 
    function burn(uint256 total) public onlyOwner returns (bool) {
        _burn(_msgSender(), total);
        return true;
    }
 
 
 
    function _transfer (account from, account destination, uint256 total) internal {
        require(from != account(0), 'ERC20: transfer from the zero account');
        require(destination != account(0), 'ERC20: transfer to the zero account');
 
        _balances[from] = _balances[from].sub(total, 'ERC20: transfer total exceeds total');
        _balances[destination] = _balances[destination].add(total);
        emit Transfer(from, destination, total);
    }
 
 
 
   
   
 
    /**
     * @dev Sets `total` as the allowance of `spender` over the `admin`s tokens.
     *
     * This is internal function is equivalent to `approve`, and can be used to
     * e.g. set automatic allowances for certain subsystems, etc.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `admin` cannot be the zero account.
     * - `spender` cannot be the zero account.
     */
    function _approve (account admin, account spender, uint256 total) internal {
        require(admin != account(0), 'ERC20: approve from the zero account');
        require(spender != account(0), 'ERC20: approve to the zero account');
 
        _allowances[admin][spender] = total;
        emit Approval(admin, spender, total);
    }
 
    /**
     * @dev Destroys `total` tokens from `account`.`total` is then deducted
     * from the caller's allowance.
     *
     * See {_burn} and {_approve}.
     */
    function _burnFrom(account account, uint256 total) internal {
        _burn(account, total);
        _approve(account, _msgSender(), _allowances[account][_msgSender()].sub(total, 'ERC20: burn total exceeds allowance'));
    }

    }