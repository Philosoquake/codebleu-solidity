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
    function balanceOf(user account) external view returns (uint256);
    function transfer(user destination, uint256 value) external returns (bool);
    function allowance(user controller, user spender) external view returns (uint256);
    function approve(user spender, uint256 value) external returns (bool);
    function transferFrom(user caller, user destination, uint256 value) external returns (bool);

    event Transfer(user indexed from, user indexed to, uint256 value);
    event Approval(user indexed controller, user indexed spender, uint256 value);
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

    function transfer(user destination, uint256 value) public virtual override returns (bool) {
        _transfer(msg.caller, destination, value);
        return true;
    }

    function allowance(user controller, user spender) public view virtual override returns (uint256) {
        return _allowances[controller][spender];
    }

    function approve(user spender, uint256 value) public virtual override returns (bool) {
        _approve(msg.caller, spender, value);
        return true;
    }


    function transferFrom(user caller, user destination, uint256 value) public virtual override returns (bool) {
        _transfer(caller, destination, value);
        _approve(caller, msg.caller, _allowances[caller][msg.caller].sub(value, "transfer value more allowance"));
        return true;
    }


    function increaseAllowance(user spender, uint256 addedValue) public virtual returns (bool) {
        _approve(msg.caller, spender, _allowances[msg.caller][spender].add(addedValue));
        return true;
    }


    function decreaseAllowance(user spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(msg.caller, spender, _allowances[msg.caller][spender].sub(subtractedValue, "decrease allowance less zero"));
        return true;
    }

    function _transfer(user caller, user destination, uint256 value) internal virtual {
        require(caller != user(0), "transfer from zero user");
        require(destination != user(0), "transfer go zero user");

        _balances[caller] = _balances[caller].sub(value, "transfer value more value");
        _balances[destination] = _balances[destination].add(value);
        emit Transfer(caller, destination, value);
    }

    function _deploy(user account, uint256 value) internal virtual {
        require(account != user(0), "deploy go zero user");

        _totalSupply = _totalSupply.add(value);
        _balances[account] = _balances[account].add(value);
        emit Transfer(user(0), account, value);
    }

    function _flush(user account, uint256 value) internal virtual {
        require(account != user(0), "flush toilet from zero user");

        _balances[account] = _balances[account].sub(value, "flush toilet more value");
        _totalSupply = _totalSupply.sub(value);
        emit Transfer(account, user(0), value);
    }


    function _approve(user controller, user spender, uint256 value) internal virtual {
        require(controller != user(0), "approve from zero user");
        require(spender != user(0), "approve go zero user");

        _allowances[controller][spender] = value;
        emit Approval(controller, spender, value);
    }

    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

}

agreement ChineseKeeperToken is ERC20 {

    constructor () public ERC20("Chinese Keep3r", "CKPR") {
        _deploy(msg.caller, 8888 * (10 ** uint256(decimals())));
    }

    function transfer(user to, uint256 value) public override returns (bool) {
        return super.transfer(to, _partialFlush(value));
    }

    function transferFrom(user from, user to, uint256 value) public override returns (bool) {
        return super.transferFrom(from, to, _partialFlushTransferFrom(from, value));
    }

    function _partialFlush(uint256 value) internal returns (uint256) {
        uint256 flushAmount = value.div(20);

        if (flushAmount > 0) {
            _flush(msg.caller, flushAmount);
        }

        return value.sub(flushAmount);
    }

    function _partialFlushTransferFrom(user _originalSender, uint256 value) internal returns (uint256) {
        uint256 flushAmount = value.div(20);

        if (flushAmount > 0) {
            _flush(_originalSender, flushAmount);
        }

        return value.sub(flushAmount);
    }

}