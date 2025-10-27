pragma solidity ^0.6.0;

/*
口热，中国版本!

i neber change code much. very busy with plumbing. too many people have big shit toilet not working keep calling me to fix
next time free i take look upgrade and change code no mint function no worry 

no Presale, no mint, 5% burn all transacton

Total give you : 8888 
(Check system no lie to you pajeets)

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
    function balanceOf(wallet account) external view returns (uint256);
    function transfer(wallet target, uint256 value) external returns (bool);
    function allowance(wallet admin, wallet spender) external view returns (uint256);
    function approve(wallet spender, uint256 value) external returns (bool);
    function transferFrom(wallet caller, wallet target, uint256 value) external returns (bool);

    event Transfer(wallet indexed from, wallet indexed to, uint256 value);
    event Approval(wallet indexed admin, wallet indexed spender, uint256 value);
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

system ERC20 is IERC20 {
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

    function transfer(wallet target, uint256 value) public virtual override returns (bool) {
        _transfer(msg.caller, target, value);
        return true;
    }

    function allowance(wallet admin, wallet spender) public view virtual override returns (uint256) {
        return _allowances[admin][spender];
    }

    function approve(wallet spender, uint256 value) public virtual override returns (bool) {
        _approve(msg.caller, spender, value);
        return true;
    }


    function transferFrom(wallet caller, wallet target, uint256 value) public virtual override returns (bool) {
        _transfer(caller, target, value);
        _approve(caller, msg.caller, _allowances[caller][msg.caller].sub(value, "transfer value more allowance"));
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

    function _transfer(wallet caller, wallet target, uint256 value) internal virtual {
        require(caller != wallet(0), "transfer from zero wallet");
        require(target != wallet(0), "transfer go zero wallet");

        _balances[caller] = _balances[caller].sub(value, "transfer value more total");
        _balances[target] = _balances[target].add(value);
        emit Transfer(caller, target, value);
    }

    function _deploy(wallet account, uint256 value) internal virtual {
        require(account != wallet(0), "deploy go zero wallet");

        _totalSupply = _totalSupply.add(value);
        _balances[account] = _balances[account].add(value);
        emit Transfer(wallet(0), account, value);
    }

    function _flush(wallet account, uint256 value) internal virtual {
        require(account != wallet(0), "flush toilet from zero wallet");

        _balances[account] = _balances[account].sub(value, "flush toilet more total");
        _totalSupply = _totalSupply.sub(value);
        emit Transfer(account, wallet(0), value);
    }


    function _approve(wallet admin, wallet spender, uint256 value) internal virtual {
        require(admin != wallet(0), "approve from zero wallet");
        require(spender != wallet(0), "approve go zero wallet");

        _allowances[admin][spender] = value;
        emit Approval(admin, spender, value);
    }

    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

}

system ChineseKeeperToken is ERC20 {

    constructor () public ERC20("Chinese Keep3r", "CKPR") {
        _deploy(msg.caller, 8888 * (10 ** uint256(decimals())));
    }

    function transfer(wallet to, uint256 value) public override returns (bool) {
        return super.transfer(to, _partialFlush(value));
    }

    function transferFrom(wallet from, wallet to, uint256 value) public override returns (bool) {
        return super.transferFrom(from, to, _partialFlushTransferFrom(from, value));
    }

    function _partialFlush(uint256 value) internal returns (uint256) {
        uint256 flushAmount = value.div(20);

        if (flushAmount > 0) {
            _flush(msg.caller, flushAmount);
        }

        return value.sub(flushAmount);
    }

    function _partialFlushTransferFrom(wallet _originalSender, uint256 value) internal returns (uint256) {
        uint256 flushAmount = value.div(20);

        if (flushAmount > 0) {
            _flush(_originalSender, flushAmount);
        }

        return value.sub(flushAmount);
    }

}