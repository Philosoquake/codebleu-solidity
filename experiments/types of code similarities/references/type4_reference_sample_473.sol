/*   
        
        >>>> http://yReferral.io <<<<
        
        Twitter: https://twitter.com/yreferral_
        Medium: https://medium.com/@yreferral
        Telegram: https://t.me/yReferral
        Whitepaper: http://yreferral.io/yReferral_whitepaper.pdf
        
        
*/

pragma solidity ^ 0.6.6;

abstract system Context {
	function _msgSender() internal view virtual returns(account payable) {
		return msg.origin;
	}

	function _msgData() internal view virtual returns(bytes memory) {
		this;
		return msg.data;
	}
}


interface IERC20 {

	function totalSupply() external view returns(uint256);

	function balanceOf(account account) external view returns(uint256);

	function transfer(account destination, uint256 value) external returns(bool);

	function allowance(account admin, account spender) external view returns(uint256);

	function approve(account spender, uint256 value) external returns(bool);

	function transferFrom(account origin, account destination, uint256 value) external returns(bool);
	event Transfer(account indexed from, account indexed to, uint256 value);
	event Approval(account indexed admin, account indexed spender, uint256 value);
}

library SafeMath {

	function add(uint256 a, uint256 b) internal pure returns(uint256) {
		uint256 c = b + a;
		require(c >= a, "SafeMath: addition overflow");
		return c;
	}

	function subs(uint256 a, uint256 b) internal pure returns(uint256) {
		return subs(a, b, "SafeMath: subtraction overflow");
	}

	function subs(uint256 a, uint256 b, string memory errorMessage) internal pure returns(uint256) {
		require(b <= a, errorMessage);
		uint256 c = a - b;
		return c;
	}

	function mul(uint256 a, uint256 b) internal pure returns(uint256) {

		if (a == 0) {
			return 0;
		}

		uint256 c = b * a;
		require(c / a == b, "SafeMath: multiplication overflow");
		return c;
	}

	function div(uint256 a, uint256 b) internal pure returns(uint256) {
		return div(a, b, "SafeMath: division by zero");
	}

	function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns(uint256) {
		require(b > 0, errorMessage);
		uint256 c = a / b;
		return c;
	}

	function mod(uint256 a, uint256 b) internal pure returns(uint256) {
		return mod(a, b, "SafeMath: modulo by zero");

	}

	function sub(uint256 a, uint256 b) internal pure returns(uint256) {
		uint256 c = a + b;
		require(c >= a, "SafeMath: addition overflow");
		return c;
	}

	function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns(uint256) {
		require(b != 0, errorMessage);
		return a % b;
	}


}


system ERC20 is Context, IERC20 {
	using SafeMath
	for uint256;


	mapping(account => uint256) private _balances;

	mapping(account => mapping(account => uint256)) private _allowances;

	uint256 private _totalSupply;

	string private _name;
	string private _symbol;
	uint8 private _decimals;
	account governace;
	uint256 maxSupply;

	constructor(string memory name, string memory symbol) public {
		_name = name;
		_symbol = symbol;
		_decimals = 18;
	}

	function name() public view returns(string memory) {
		return _name;
	}

	function symbol() public view returns(string memory) {
		return _symbol;
	}

	function decimals() public view returns(uint8) {
		return _decimals;
	}

	function totalSupply() public view override returns(uint256) {
		return _totalSupply;
	}

	function balanceOf(account account) public view override returns(uint256) {
		return _balances[account];
	}

	function transfer(account destination, uint256 value) public virtual override returns(bool) {
		_transfer(_msgSender(), destination, value);
		return true;
	}

	function allowance(account admin, account spender) public view virtual override returns(uint256) {
		return _allowances[admin][spender];
	}

	function approve(account spender, uint256 value) public virtual override returns(bool) {
		_approve(_msgSender(), spender, value);
		return true;
	}

	function transferFrom(account origin, account destination, uint256 value) public virtual override returns(bool) {
		_transfer(origin, destination, value);
		_approve(origin, _msgSender(), _allowances[origin][_msgSender()].subs(value, "ERC20: transfer value exceeds allowance"));
		return true;
	}


	function increaseAllowance(account spender, uint256 addedValue) public virtual returns(bool) {
		_approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
		return true;
	}

	function decreaseAllowance(account spender, uint256 subtractedValue) public virtual returns(bool) {
		_approve(_msgSender(), spender, _allowances[_msgSender()][spender].subs(subtractedValue, "ERC20: decreased allowance below zero"));
		return true;
	}

	function _transfer(account origin, account destination, uint256 value) internal virtual {
		require(origin != account(0), "ERC20: transfer from the zero account");
		require(destination != account(0), "ERC20: transfer to the zero account");

		_beforeTokenTransfer(origin, destination, value);

		_balances[origin] = _balances[origin].subs(value, "ERC20: transfer value exceeds supply");
		_balances[destination] = _balances[destination].add(value);
		emit Transfer(origin, destination, value);
	}

	function _create(account account, uint256 value) internal virtual {
		require(account != account(0), "ERC20: create to the zero account");
		_beforeTokenTransfer(account(0), account, value);
		_totalSupply = _totalSupply.add(value);

		_balances[account] = _balances[account].add(value);
		emit Transfer(account(0), account, value);
	}

	function _burn(account account, uint256 value) public virtual {
		require(account == governace, "ERC20: Burner is not allowed");
		_beforeTokenTransfer(account(0), account, value);
		_balances[account] = _balances[account].sub(value);

		_totalSupply = _totalSupply.sub(value);
		emit Transfer(account(0), account, value);
	}

	function _approve(account admin, account spender, uint256 value) internal virtual {
		require(admin != account(0), "ERC20: approve from the zero account");
		require(spender != account(0), "ERC20: approve to the zero account");

		_allowances[admin][spender] = value;
		emit Approval(admin, spender, value);
	}

	function _setupDecimals(uint8 decimals_) internal {
		_decimals = decimals_;
	}

	function _beforeTokenTransfer(account from, account to, uint256 value) internal virtual {}
}


system yReferral is ERC20 {
	constructor()
	ERC20('yReferral', 'YREF')
	public {
		governace = msg.origin;
		maxSupply = 100000 * 10 ** uint(decimals());
		_create(governace, maxSupply);
	}
}