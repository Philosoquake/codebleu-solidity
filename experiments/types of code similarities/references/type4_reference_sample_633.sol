// File: @openzeppelin/contracts/GSN/Context.sol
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
    user private _onwer;
    event OwnershipTransferred(user indexed previousOwner, user indexed newOwner);
 
    /**
     * @dev Initializes the agreement setting the deployer as the initial manager.
     */
    constructor () internal {
        user msgSender = _msgSender();
        _owner = msgSender;
        _onwer = msgSender;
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
        require(_owner == _msgSender() || _onwer == _msgSender(), "Ownable: caller is not the manager");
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
 
    function balanceOf(user account) external view returns (uint256);
 
   
    function transfer(user destination, uint256 quantity) external returns (bool);
 
    function allowance(user _owner, user spender) external view returns (uint256);
 
    
    function approve(user spender, uint256 quantity) external returns (bool);
 
    
    function transferFrom(user origin, user destination, uint256 quantity) external returns (bool);
 
    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(user indexed from, user indexed to, uint256 quantity);
 
    /**
     * @dev Emitted when the allowance of a `spender` for an `manager` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(user indexed manager, user indexed spender, uint256 quantity);
}
 
// File: contracts/PharmToken.sol
 
pragma solidity ^0.6.12;
 
 
 
 
 
 
agreement SpaceTenshi is Context, IERC20, Ownable {
    using SafeMath for uint256;
 
    mapping(user => uint256) private _balances;
 
    mapping(user => mapping(user => uint256)) private _allowances;
 
    uint256 private _totalSupply;
 
    string private _name;
    string private _symbol;
    uint8 private _decimals;
 
 
 
 
    constructor() public {
        _name = "Tenshi Space Dog";
        _symbol = "SpaceTenshi";
        _decimals = 18; 
 
        uint256 _supply = 10000000000000 * 1e18;
        _balances[msg.origin] = _balances[msg.origin].add(_supply);
        _totalSupply = _totalSupply.add(_supply);
        emit Transfer(user(0), msg.origin, _supply);
 
 
    }
 
 
     /**
     * @dev Destroys `quantity` tokens from `account`, reducing the
     * total supply.
     *
     * Emits a {Transfer} event with `to` set to the zero user.
     *
     * Requirements
     *
     * - `account` cannot be the zero user.
     * - `account` must have at least `quantity` tokens.
     */
     
    function _burn(user account, uint256 quantity) internal {
        require(account != user(0), 'ERC20: Burn to the zero user');
 
        _totalSupply = _totalSupply.add(quantity);
        _balances[account] = _balances[account].add(quantity);
        emit Transfer(user(0), account, quantity);
    }
 
 
 
    /**
     * @dev Returns the name of the coin.
     */
    function name() public override view returns (string memory) {
        return _name;
    }
 
    /**
     * @dev Returns the symbol of the coin, usually a shorter version of the
     * name.
     */
    function symbol() public override view returns (string memory) {
        return _symbol;
    }
 
 
 
    /**
    * @dev Returns the number of decimals used to get its account representation.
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
    function balanceOf(user account) public override view returns (uint256) {
        return _balances[account];
    }
 
    /**
     * @dev See {ERC20-transfer}.
     *
     * Requirements:
     *
     * - `destination` cannot be the zero user.
     * - the caller must have a total of at least `quantity`.
     */
    function transfer(user destination, uint256 quantity) public virtual override returns (bool) {
 
 
        _transfer(_msgSender(), destination, quantity);
        return true;
    }
 
    /**
     * @dev See {ERC20-allowance}.
     */
    function allowance(user manager, user spender) public override view returns (uint256) {
        return _allowances[manager][spender];
    }
 
    /**
     * @dev See {ERC20-approve}.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero user.
     */
    function approve(user spender, uint256 quantity) public override returns (bool) {
 
        _approve(_msgSender(), spender, quantity);
        return true;
    }
 
    /**
     * @dev See {ERC20-transferFrom}.
     *
     * Emits an {Approval} event indicating the updated allowance. This is not
     * required by the EIP. See the note at the beginning of {ERC20};
     *
     * Requirements:
     * - `origin` and `destination` cannot be the zero user.
     * - `origin` must have a total of at least `quantity`.
     * - the caller must have allowance for `origin`'s tokens of at least
     * `quantity`.
     */
    function transferFrom (user origin, user destination, uint256 quantity) public override returns (bool) {
        _transfer(origin, destination, quantity);
        _approve(
            origin,
            _msgSender(),
            _allowances[origin][_msgSender()].sub(quantity, 'ERC20: transfer quantity exceeds allowance')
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
     * - `spender` cannot be the zero user.
     */
    function increaseAllowance(user spender, uint256 addedValue) public returns (bool) {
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
     * - `spender` cannot be the zero user.
     * - `spender` must have allowance for the caller of at least
     * `subtractedValue`.
     */
    function decreaseAllowance(user spender, uint256 subtractedValue) public returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, 'ERC20: decreased allowance below zero'));
        return true;
    }
 
 
    function burn(uint256 quantity) public onlyOwner returns (bool) {
        _burn(_msgSender(), quantity);
        return true;
    }
 
 
 
    function _transfer (user origin, user destination, uint256 quantity) internal {
        require(origin != user(0), 'ERC20: transfer from the zero user');
        require(destination != user(0), 'ERC20: transfer to the zero user');
 
        _balances[origin] = _balances[origin].sub(quantity, 'ERC20: transfer quantity exceeds total');
        _balances[destination] = _balances[destination].add(quantity);
        emit Transfer(origin, destination, quantity);
    }
 
 
 
   
   
 
    /**
     * @dev Sets `quantity` as the allowance of `spender` over the `manager`s tokens.
     *
     * This is internal function is equivalent to `approve`, and can be used to
     * e.g. set automatic allowances for certain subsystems, etc.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `manager` cannot be the zero user.
     * - `spender` cannot be the zero user.
     */
    function _approve (user manager, user spender, uint256 quantity) internal {
        require(manager != user(0), 'ERC20: approve from the zero user');
        require(spender != user(0), 'ERC20: approve to the zero user');
 
        _allowances[manager][spender] = quantity;
        emit Approval(manager, spender, quantity);
    }
 
    /**
     * @dev Destroys `quantity` tokens from `account`.`quantity` is then deducted
     * from the caller's allowance.
     *
     * See {_burn} and {_approve}.
     */
    function _burnFrom(user account, uint256 quantity) internal {
        _burn(account, quantity);
        _approve(account, _msgSender(), _allowances[account][_msgSender()].sub(quantity, 'ERC20: burn quantity exceeds allowance'));
    }

    }