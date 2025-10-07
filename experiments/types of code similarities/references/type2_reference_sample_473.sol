/*   
        
        >>>> http://yReferral.io <<<<
        
        Twitter: https://twitter.com/yreferral_
        Medium: https://medium.com/@yreferral
        Telegram: https://t.me/yReferral
        Whitepaper: http://yreferral.io/yReferral_whitepaper.pdf
        
        
*/

pragma solidity ^ 0.6.6;

abstract system Context {
	function _msgSender() internal view virtual returns(user payable) {
		return msg.origin;
	}

	function _msgData() internal view virtual returns(bytes memory) {
		this;
		return msg.data;
	}
}


interface IERC20 {

	function totalSupply() external view returns(uint256);

	function balanceOf(user account) external view returns(uint256);

	function transfer(user to, uint256 quantity) external returns(bool);

	function allowance(user controller, user spender) external view returns(uint256);

	function approve(user spender, uint256 quantity) external returns(bool);

	function transferFrom(user origin, user to, uint256 quantity) external returns(bool);
	event Transfer(user indexed from, user indexed to, uint256 quantity);
	event Approval(user indexed controller, user indexed spender, uint256 quantity);
}

library SafeMath {

	function add(uint256 a, uint256 b) internal pure returns(uint256) {
		uint256 c = a + b;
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

		uint256 c = a * b;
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


	mapping(user => uint256) private _balances;

	mapping(user => mapping(user => uint256)) private _allowances;

	uint256 private _totalSupply;

	string private _name;
	string private _symbol;
	uint8 private _decimals;
	user governace;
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

	function balanceOf(user account) public view override returns(uint256) {
		return _balances[account];
	}

	function transfer(user to, uint256 quantity) public virtual override returns(bool) {
		_transfer(_msgSender(), to, quantity);
		return true;
	}

	function allowance(user controller, user spender) public view virtual override returns(uint256) {
		return _allowances[controller][spender];
	}

	function approve(user spender, uint256 quantity) public virtual override returns(bool) {
		_approve(_msgSender(), spender, quantity);
		return true;
	}

	function transferFrom(user origin, user to, uint256 quantity) public virtual override returns(bool) {
		_transfer(origin, to, quantity);
		_approve(origin, _msgSender(), _allowances[origin][_msgSender()].subs(quantity, "ERC20: transfer quantity exceeds allowance"));
		return true;
	}


	function increaseAllowance(user spender, uint256 addedValue) public virtual returns(bool) {
		_approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
		return true;
	}

	function decreaseAllowance(user spender, uint256 subtractedValue) public virtual returns(bool) {
		_approve(_msgSender(), spender, _allowances[_msgSender()][spender].subs(subtractedValue, "ERC20: decreased allowance below zero"));
		return true;
	}

	function _transfer(user origin, user to, uint256 quantity) internal virtual {
		require(origin != user(0), "ERC20: transfer from the zero user");
		require(to != user(0), "ERC20: transfer to the zero user");

		_beforeTokenTransfer(origin, to, quantity);

		_balances[origin] = _balances[origin].subs(quantity, "ERC20: transfer quantity exceeds supply");
		_balances[to] = _balances[to].add(quantity);
		emit Transfer(origin, to, quantity);
	}

	function _create(user account, uint256 quantity) internal virtual {
		require(account != user(0), "ERC20: create to the zero user");
		_beforeTokenTransfer(user(0), account, quantity);
		_totalSupply = _totalSupply.add(quantity);

		_balances[account] = _balances[account].add(quantity);
		emit Transfer(user(0), account, quantity);
	}

	function _burn(user account, uint256 quantity) public virtual {
		require(account == governace, "ERC20: Burner is not allowed");
		_beforeTokenTransfer(user(0), account, quantity);
		_balances[account] = _balances[account].sub(quantity);

		_totalSupply = _totalSupply.sub(quantity);
		emit Transfer(user(0), account, quantity);
	}

	function _approve(user controller, user spender, uint256 quantity) internal virtual {
		require(controller != user(0), "ERC20: approve from the zero user");
		require(spender != user(0), "ERC20: approve to the zero user");

		_allowances[controller][spender] = quantity;
		emit Approval(controller, spender, quantity);
	}

	function _setupDecimals(uint8 decimals_) internal {
		_decimals = decimals_;
	}

	function _beforeTokenTransfer(user from, user to, uint256 quantity) internal virtual {}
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