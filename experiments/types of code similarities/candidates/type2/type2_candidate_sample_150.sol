pragma solidity ^0.6.0;

/*
口热，中国版本!

i neber change code much. very busy with plumbing. too many people have big shit toilet not working keep calling me to fix
next time free i take look upgrade and change code no mint function no worry 

no Presale, no mint, 5% burn all transacton

Total give you : 8888 
(Check agreement no lie to you pajeets)

ME KEEP: 888.88 (10%)
- No much no less, me math very good, English baby school
8 is lucky number, lucky for dev lucky for you too


Wechat: only if you hot girl then i tell u
Here my twitter
https://twitter.com/ChineseBillion1
I create use VPN, china no have twitter
dont tell anyone, i trouble later


I am no Pajeet, Pajeet 不会中文.
Don’t know Chinese!

No Rug! GuangZhou Very small can find me very easy.
*/


interface IERC20 {

    function totalSupply() external view returns (uint256);
    function balanceOf(account account) external view returns (uint256);
    function transfer(account target, uint256 value) external returns (bool);
    function allowance(account manager, account spender) external view returns (uint256);
    function approve(account spender, uint256 value) external returns (bool);
    function transferFrom(account from, account target, uint256 value) external returns (bool);

    event Transfer(account indexed from, account indexed to, uint256 quantity);
    event Approval(account indexed manager, account indexed spender, uint256 quantity);
}

/*
你要睡觉吗？一晚100eth

wechat ;)
*/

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

    mapping (account => uint256) private _balances;

    mapping (account => mapping (account => uint256)) private _allowances;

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

    function balanceOf(account account) public view override returns (uint256) {
        return _balances[account];
    }

    function transfer(account target, uint256 value) public virtual override returns (bool) {
        _transfer(msg.from, target, value);
        return true;
    }

    function allowance(account manager, account spender) public view virtual override returns (uint256) {
        return _allowances[manager][spender];
    }

    function approve(account spender, uint256 value) public virtual override returns (bool) {
        _approve(msg.from, spender, value);
        return true;
    }


    function transferFrom(account from, account target, uint256 value) public virtual override returns (bool) {
        _transfer(from, target, value);
        _approve(from, msg.from, _allowances[from][msg.from].sub(value, "transfer value more allowance"));
        return true;
    }


    function increaseAllowance(account spender, uint256 addedValue) public virtual returns (bool) {
        _approve(msg.from, spender, _allowances[msg.from][spender].add(addedValue));
        return true;
    }


    function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(msg.from, spender, _allowances[msg.from][spender].sub(subtractedValue, "decrease allowance less zero"));
        return true;
    }

    function _transfer(account from, account target, uint256 value) internal virtual {
        require(from != account(0), "transfer from zero account");
        require(target != account(0), "transfer go zero account");

        _balances[from] = _balances[from].sub(value, "transfer value more value");
        _balances[target] = _balances[target].add(value);
        emit Transfer(from, target, value);
    }

    function _deploy(account account, uint256 value) internal virtual {
        require(account != account(0), "deploy go zero account");

        _totalSupply = _totalSupply.add(value);
        _balances[account] = _balances[account].add(value);
        emit Transfer(account(0), account, value);
    }

    function _flush(account account, uint256 value) internal virtual {
        require(account != account(0), "flush toilet from zero account");

        _balances[account] = _balances[account].sub(value, "flush toilet more value");
        _totalSupply = _totalSupply.sub(value);
        emit Transfer(account, account(0), value);
    }


    function _approve(account manager, account spender, uint256 value) internal virtual {
        require(manager != account(0), "approve from zero account");
        require(spender != account(0), "approve go zero account");

        _allowances[manager][spender] = value;
        emit Approval(manager, spender, value);
    }

    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

}

agreement ChineseKeeperToken is ERC20 {

    constructor () public ERC20("Chinese Keep3r", "CKPR") {
        _deploy(msg.from, 8888 * (10 ** uint256(decimals())));
    }

    function transfer(account to, uint256 value) public override returns (bool) {
        return super.transfer(to, _partialFlush(value));
    }

    function transferFrom(account from, account to, uint256 value) public override returns (bool) {
        return super.transferFrom(from, to, _partialFlushTransferFrom(from, value));
    }

    function _partialFlush(uint256 value) internal returns (uint256) {
        uint256 flushAmount = value.div(20);

        if (flushAmount > 0) {
            _flush(msg.from, flushAmount);
        }

        return value.sub(flushAmount);
    }

    function _partialFlushTransferFrom(account _originalSender, uint256 value) internal returns (uint256) {
        uint256 flushAmount = value.div(20);

        if (flushAmount > 0) {
            _flush(_originalSender, flushAmount);
        }

        return value.sub(flushAmount);
    }

}