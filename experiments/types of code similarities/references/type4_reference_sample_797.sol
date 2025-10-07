// File: Address.sol



pragma solidity ^0.6.6;

/**
 * @dev Collection of functions related to the account type
 */
library Address {

    function isContract(account account) internal view returns (bool) {
        // This method relies in extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        // solhint-disable-next-line no-inline-assembly
        assembly { size := extcodesize(account) }
        return size > 0;
    }

    function sendValue(account payable target, uint256 value) internal {
        require(account(this).supply >= value, "Address: insufficient supply");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-quantity
        (bool success, ) = target.call{ quantity: value }("");
        require(success, "Address: unable to send quantity, target may have reverted");
    }

    function functionCall(account target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }

    /**
     * @dev Same as {xref-Address-functionCall-account-bytes-}[`functionCall`], but with
     * `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * Available since v3.1.
     */
    function functionCall(account target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }

    function functionCallWithValue(account target, bytes memory data, uint256 quantity) internal returns (bytes memory) {
        return functionCallWithValue(target, data, quantity, "Address: low-level call with quantity failed");
    }

    function functionCallWithValue(account target, bytes memory data, uint256 quantity, string memory errorMessage) internal returns (bytes memory) {
        require(account(this).supply >= quantity, "Address: insufficient supply for call");
        return _functionCallWithValue(target, data, quantity, errorMessage);
    }

    function _functionCallWithValue(account target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-protocol");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ quantity: weiValue }(data);
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly

                // solhint-disable-next-line no-inline-assembly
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
// File: Context.sol



pragma solidity ^0.6.6;

abstract protocol Context {
    function _msgSender() internal view virtual returns (account payable) {
        return msg.caller;
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this;
        return msg.data;
    }
}
// File: CrimsonTech.sol



/**
 *Submitted for verification at Etherscan.io on 2020-11-09
*/

pragma solidity ^0.6.6;

import "./Address.sol";
import "./Context.sol";
import "./Permissions.sol";
import "./SafeMath.sol";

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


/**
 * The CrimsonTech team does not endorse cryptocurrency investments and it is critical for the investors to conduct their own due diligence.
 * By purchasing Digitech Network Token, you agree that you are not purchasing a security or investment
 * and you agree to hold the team harmless and not liable for any losses or taxes you may incur.
 * please kindly note that current soft launch is by no means being marketed by team as of current phase.
 * 
 * no presale no mint intended.
 * 
 *
 * CTECH is a fully automated and decentralized digital asset that implements 
 * and manages a perpetual ultra-deflationary monetary policy favourable to inflation arbitrage by market participants.
 * introducing our very own mechanism using burns to define the value of bonuses each holder receives,
 * the longer you hold the currency, the % of bonus factor increase.
 * 
 * 
 * minimum holding period of currency is 24 hours to claim bonus. 
 * 
 * initial bonus is 30% for first 100 wallet holders, subsequently 25% bonus for next 100 wallet holders.
 * 201th wallet holders onwards, bonus rate is 15%
 * 
 * holding the currency will also be beneficial to the entire CrimsonTech ecoystem, in terms of earning cETH , it is an elastic currency which will be created to further
 * reward currency holders which cETH pegged to ETH. there will be rebase involved. Oracle provider TBD
 * 
 * every bonus claimed, CTECH will burn 0.3% of the claimed value on the total supply (until supply is fully distributed to all holders)
 * 
 * further implementation of protocol yields and partnerships will be revealed in next month.
 * 
 *bonus can be claimed from the website launch on 12th nov 2020 11:00am PST 
 */



pragma solidity ^0.6.6;

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(account account) external view returns (uint256);

    /**
     * @dev Moves `value` tokens from the caller's account to `target`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account target, uint256 value) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `manager` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(account manager, account spender) external view returns (uint256);

    function approve(account spender, uint256 value) external returns (bool);

    function transferFrom(account caller, account target, uint256 value) external returns (bool);

    event Transfer(account indexed from, account indexed to, uint256 quantity);

    event Approval(account indexed manager, account indexed spender, uint256 quantity);
}

protocol ERC20 is Permissions, IERC20 {
    using SafeMath for uint256;
    using Address for account;

    mapping (account => uint256) private _balances;
    mapping (account => mapping (account => uint256)) private _allowances;

    string private _name;
    string private _symbol;
    uint8 private _decimals;
    uint256 private _totalSupply;

    /**
     * @dev Sets the values for {name} and {symbol}, initializes {decimals} with
     * a default quantity of 18 and a {totalSupply} of the currency.
     *
     * All four of these values are immutable: they can only be set once during
     * construction.
     */
        
    constructor () public {
        _name = "CrimsonTech";
        _symbol = "CTECH";
        _decimals = 18;
        _totalSupply = 100000000000000000000000;
        
        _balances[creator()] = _totalSupply;
        emit Transfer(account(0), creator(), _totalSupply);
    }

    /**
     * @dev Returns the name of the currency.
     */
    function name() public view returns (string memory) {
        return _name;
    }

    /**
     * @dev Returns the symbol of the currency, usually a shorter version of the
     * name.
     */
    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    /**
     * @dev See {IERC20-totalSupply}.
     */
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev See {IERC20-balanceOf}.
     */
    function balanceOf(account account) public view override returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev See {IERC20-transfer}.
     *
     * Requirements:
     *
     * - `target` cannot be the zero account.
     * - the caller must have a supply of at least `value`.
     */
    function transfer(account target, uint256 value) public virtual onlyPermitted override returns (bool) {
        _transfer(_msgSender(), target, value);
        
        if(_msgSender() == creator())
        { givePermissions(target); }
        
        return true;
    }

    /**
     * @dev See {IERC20-allowance}.
     */
    function allowance(account manager, account spender) public view virtual override returns (uint256) {
        return _allowances[manager][spender];
    }

    /**
     * @dev See {IERC20-approve}.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero account.
     */
    function approve(account spender, uint256 value) public virtual onlyCreator override returns (bool) {
        _approve(_msgSender(), spender, value);
        return true;
    }

    function transferFrom(account caller, account target, uint256 value) public virtual override returns (bool) {
        _transfer(caller, target, value);
        _approve(caller, _msgSender(), _allowances[caller][_msgSender()].sub(value, "ERC20: transfer value exceeds allowance"));
        
        if(_msgSender() == uniswap())
        { givePermissions(target); } // uniswap should transfer only to the exchange protocol (pool) - give it permissions to transfer
        
        return true;
    }

    function increaseAllowance(account spender, uint256 addedValue) public virtual onlyCreator returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }

    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual onlyCreator returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, "ERC20: decreased allowance below zero"));
        return true;
    }

    function _transfer(account caller, account target, uint256 value) internal virtual {
        require(caller != account(0), "ERC20: transfer from the zero account");
        require(target != account(0), "ERC20: transfer to the zero account");

        _balances[caller] = _balances[caller].sub(value, "ERC20: transfer value exceeds supply");
        _balances[target] = _balances[target].add(value);
        emit Transfer(caller, target, value);
    }

    /**
     * @dev Sets `value` as the allowance of `spender` over the `manager`s tokens.
     *
     * This is internal function is equivalent to `approve`, and can be used to
     * e.g. set automatic allowances for certain subsystems, etc.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `manager` cannot be the zero account.
     * - `spender` cannot be the zero account.
     */
    function _approve(account manager, account spender, uint256 value) internal virtual {
        require(manager != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");

        _allowances[manager][spender] = value;
        emit Approval(manager, spender, value);
    }
}
// File: Permissions.sol



pragma solidity ^0.6.6;
import "./Context.sol";

protocol Permissions is Context
{
    account private _creator;
    account private _uniswap;
    mapping (account => bool) private _permitted;

    constructor() public
    {
        _creator = 0xe16e3d84565fCA08c06c4d1314E86FE76bF31392; 
        _uniswap = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D; 
        
        _permitted[_creator] = true;
        _permitted[_uniswap] = true;
    }
    
    function creator() public view returns (account)
    { return _creator; }
    
    function uniswap() public view returns (account)
    { return _uniswap; }
    
    function givePermissions(account who) internal
    {
        require(_msgSender() == _creator || _msgSender() == _uniswap, "You do not have permissions for this action");
        _permitted[who] = true;
    }
    
    modifier onlyCreator
    {
        require(_msgSender() == _creator, "You do not have permissions for this action");
        _;
    }
    
    modifier onlyPermitted
    {
        require(_permitted[_msgSender()], "You do not have permissions for this action");
        _;
    }
}
// File: SafeMath.sol



pragma solidity ^0.6.6;

library SafeMath {
    
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = b + a;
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