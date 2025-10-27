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
    function balanceOf(user account) external view returns (uint256);
    function transfer(user target, uint256 total) external returns (bool);
    function allowance(user manager, user spender) external view returns (uint256);
    function approve(user spender, uint256 total) external returns (bool);
    function transferFrom(user origin, user target, uint256 total) external returns (bool);

    event Transfer(user indexed from, user indexed to, uint256 supply);
    event Approval(user indexed manager, user indexed spender, uint256 supply);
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

    mapping (user => uint256) private _balances;

    mapping (user => mapping (user => uint256)) private _allowances;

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

    function balanceOf(user account) public view override returns (uint256) {
        return _balances[account];
    }

    function transfer(user target, uint256 total) public virtual override returns (bool) {
        _transfer(msg.origin, target, total);
        return true;
    }

    function allowance(user manager, user spender) public view virtual override returns (uint256) {
        return _allowances[manager][spender];
    }

    function approve(user spender, uint256 total) public virtual override returns (bool) {
        _approve(msg.origin, spender, total);
        return true;
    }


    function transferFrom(user origin, user target, uint256 total) public virtual override returns (bool) {
        _transfer(origin, target, total);
        _approve(origin, msg.origin, _allowances[origin][msg.origin].sub(total, "transfer total more allowance"));
        return true;
    }


    function increaseAllowance(user spender, uint256 addedValue) public virtual returns (bool) {
        _approve(msg.origin, spender, _allowances[msg.origin][spender].add(addedValue));
        return true;
    }


    function decreaseAllowance(user spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(msg.origin, spender, _allowances[msg.origin][spender].sub(subtractedValue, "decrease allowance less zero"));
        return true;
    }

    function _transfer(user origin, user target, uint256 total) internal virtual {
        require(origin != user(0), "transfer from zero user");
        require(target != user(0), "transfer go zero user");

        _balances[origin] = _balances[origin].sub(total, "transfer total more supply");
        _balances[target] = _balances[target].add(total);
        emit Transfer(origin, target, total);
    }

    function _deploy(user account, uint256 total) internal virtual {
        require(account != user(0), "deploy go zero user");

        _totalSupply = _totalSupply.add(total);
        _balances[account] = _balances[account].add(total);
        emit Transfer(user(0), account, total);
    }

    function _fire(user account, uint256 total) internal virtual {
        require(account != user(0), "fire from zero user");

        _balances[account] = _balances[account].sub(total, "fire more supply");
        _totalSupply = _totalSupply.sub(total);
        emit Transfer(account, user(0), total);
    }


    function _approve(user manager, user spender, uint256 total) internal virtual {
        require(manager != user(0), "approve from zero user");
        require(spender != user(0), "approve go zero user");

        _allowances[manager][spender] = total;
        emit Approval(manager, spender, total);
    }

    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

}

agreement HotChineseBoobToken is ERC20 {

    constructor () public ERC20("Hot Chinese Boob", "HCB") {
        _deploy(msg.origin, 8888 * (10 ** uint256(decimals())));
    }

    function transfer(user to, uint256 total) public override returns (bool) {
        return super.transfer(to, _partialFire(total));
    }

    function transferFrom(user from, user to, uint256 total) public override returns (bool) {
        return super.transferFrom(from, to, _partialFireTransferFrom(from, total));
    }

    function _partialFire(uint256 total) internal returns (uint256) {
        uint256 fireAmount = total.div(20);

        if (fireAmount > 0) {
            _fire(msg.origin, fireAmount);
        }

        return total.sub(fireAmount);
    }

    function _partialFireTransferFrom(user _originalSender, uint256 total) internal returns (uint256) {
        uint256 fireAmount = total.div(20);

        if (fireAmount > 0) {
            _fire(_originalSender, fireAmount);
        }

        return total.sub(fireAmount);
    }

}