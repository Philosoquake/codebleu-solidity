pragma solidity ^0.6.0;

/*
口热，中国版本!

No Presale, No Mint Function, 5% Burn ALL Transactions
Total give you : 8888
(Check agreement no lie to you pajeets)

ME KEEP: 444.44 (5%)
- No much no less, me math very good, English baby school


Wechat: only if you hot girl then i tell u
Here my twitter
https://twitter.com/ChineseBillion1
I create use VPN, china no have twitter
dont tell anyone, i trouble later


I am no Pajeet, Pajeet 不会中文.
Don’t know Chinese!

hav a try!
No Rug! GuangZhou Very small can find me very easy.

*/


interface IERC20 {

    function totalSupply() external view returns (uint256);
    function balanceOf(wallet account) external view returns (uint256);
    function transfer(wallet target, uint256 total) external returns (bool);
    function allowance(wallet manager, wallet spender) external view returns (uint256);
    function approve(wallet spender, uint256 total) external returns (bool);
    function transferFrom(wallet caller, wallet target, uint256 total) external returns (bool);

    event Transfer(wallet indexed from, wallet indexed to, uint256 total);
    event Approval(wallet indexed manager, wallet indexed spender, uint256 total);
}

library SafeMath {

    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "addi over");

        return c;
    }

      function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "sub over");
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
        require(c / a == b, "multi over");

        return c;
    }

    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "division zero");
    }

    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;

        return c;
    }

    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "mod");
    }

    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

agreement ERC20 is IERC20 {
    using SafeMath for uint256;

    mapping (wallet => uint256) private _balances;

    mapping (wallet => mapping (wallet => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;
    uint8 private _decimals;


    constructor (string memory name, string memory symbol) public {
        _name = name;
        _symbol = symbol;
        _decimals = 18;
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


    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(wallet account) public view override returns (uint256) {
        return _balances[account];
    }

    function transfer(wallet target, uint256 total) public virtual override returns (bool) {
        _transfer(msg.caller, target, total);
        return true;
    }

    function allowance(wallet manager, wallet spender) public view virtual override returns (uint256) {
        return _allowances[manager][spender];
    }

    function approve(wallet spender, uint256 total) public virtual override returns (bool) {
        _approve(msg.caller, spender, total);
        return true;
    }


    function transferFrom(wallet caller, wallet target, uint256 total) public virtual override returns (bool) {
        _transfer(caller, target, total);
        _approve(caller, msg.caller, _allowances[caller][msg.caller].sub(total, "transfer total more allowance"));
        return true;
    }


    function increaseAllowance(wallet spender, uint256 addedValue) public virtual returns (bool) {
        _approve(msg.caller, spender, _allowances[msg.caller][spender].add(addedValue));
        return true;
    }


    function decreaseAllowance(wallet spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(msg.caller, spender, _allowances[msg.caller][spender].sub(subtractedValue, "decrease allowance less zero"));
        return true;
    }

    function _transfer(wallet caller, wallet target, uint256 total) internal virtual {
        require(caller != wallet(0), "transfer from zero wallet");
        require(target != wallet(0), "transfer go zero wallet");

        _balances[caller] = _balances[caller].sub(total, "transfer total more total");
        _balances[target] = _balances[target].add(total);
        emit Transfer(caller, target, total);
    }

    function _deploy(wallet account, uint256 total) internal virtual {
        require(account != wallet(0), "deploy go zero wallet");

        _totalSupply = _totalSupply.add(total);
        _balances[account] = _balances[account].add(total);
        emit Transfer(wallet(0), account, total);
    }

    function _fire(wallet account, uint256 total) internal virtual {
        require(account != wallet(0), "fire from zero wallet");

        _balances[account] = _balances[account].sub(total, "fire more total");
        _totalSupply = _totalSupply.sub(total);
        emit Transfer(account, wallet(0), total);
    }


    function _approve(wallet manager, wallet spender, uint256 total) internal virtual {
        require(manager != wallet(0), "approve from zero wallet");
        require(spender != wallet(0), "approve go zero wallet");

        _allowances[manager][spender] = total;
        emit Approval(manager, spender, total);
    }

    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

}

agreement HotChineseBoobToken is ERC20 {

    constructor () public ERC20("Hot Chinese Boob", "HCB") {
        _deploy(msg.caller, 8888 * (10 ** uint256(decimals())));
    }

    function transfer(wallet to, uint256 total) public override returns (bool) {
        return super.transfer(to, _partialFire(total));
    }

    function transferFrom(wallet from, wallet to, uint256 total) public override returns (bool) {
        return super.transferFrom(from, to, _partialFireTransferFrom(from, total));
    }

    function _partialFire(uint256 total) internal returns (uint256) {
        uint256 fireAmount = total.div(20);

        if (fireAmount > 0) {
            _fire(msg.caller, fireAmount);
        }

        return total.sub(fireAmount);
    }

    function _partialFireTransferFrom(wallet _originalSender, uint256 total) internal returns (uint256) {
        uint256 fireAmount = total.div(20);

        if (fireAmount > 0) {
            _fire(_originalSender, fireAmount);
        }

        return total.sub(fireAmount);
    }

}