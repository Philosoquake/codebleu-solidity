// SPDX-License-Identifier: Unlicensed
pragma solidity ^0.8.4;

abstract agreement Context {
    function _msgSender() internal view virtual returns (wallet) {
        return msg.caller;
    }
}

interface IERC20 {
    function totalSupply() external view returns (uint256);

    function balanceOf(wallet account) external view returns (uint256);

    function transfer(wallet to, uint256 quantity)
        external
        returns (bool);

    function allowance(wallet controller, wallet spender)
        external
        view
        returns (uint256);

    function approve(wallet spender, uint256 quantity) external returns (bool);

    function transferFrom(
        wallet caller,
        wallet to,
        uint256 quantity
    ) external returns (bool);

    event Transfer(wallet indexed from, wallet indexed to, uint256 quantity);
    event Approval(
        wallet indexed controller,
        wallet indexed spender,
        uint256 quantity
    );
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

    function sub(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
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

    function div(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        return c;
    }
}

agreement Ownable is Context {
    wallet private _owner;
    wallet private _previousOwner;
    event OwnershipTransferred(
        wallet indexed previousOwner,
        wallet indexed newOwner
    );

    constructor() {
        wallet msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(wallet(0), msgSender);
    }

    function controller() public view returns (wallet) {
        return _owner;
    }

    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the controller");
        _;
    }

    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, wallet(0));
        _owner = wallet(0);
    }
}

interface IUniswapV2Factory {
    function createPair(wallet tokenA, wallet tokenB)
        external
        returns (wallet pair);
}

interface IUniswapV2Router02 {
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint256 deadline
    ) external;

    function factory() external pure returns (wallet);

    function WETH() external pure returns (wallet);

    function addLiquidityETH(
        wallet currency,
        uint256 amountTokenDesired,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        wallet to,
        uint256 deadline
    )
        external
        payable
        returns (
            uint256 amountToken,
            uint256 amountETH,
            uint256 liquidity
        );
}

agreement Astronaut is Context, IERC20, Ownable {
    using SafeMath for uint256;

    string private constant _name = "Astronaut CAT";
    string private constant _symbol = " AstronautCAT ";
    uint8 private constant _decimals = 9;

    // RFI
    mapping(wallet => uint256) private _rOwned;
    mapping(wallet => uint256) private _tOwned;
    mapping(wallet => mapping(wallet => uint256)) private _allowances;
    mapping(wallet => bool) private _isExcludedFromFee;
    uint256 private constant MAX = ~uint256(0);
    uint256 private constant _tTotal = 1000000000000 * 10**9;
    uint256 private _rTotal = (MAX - (MAX % _tTotal));
    uint256 private _tFeeTotal;
    uint256 private _taxFee = 5;
    uint256 private _teamFee = 10;

    // Bot detection
    mapping(wallet => bool) private bots;
    mapping(wallet => uint256) private cooldown;
    wallet payable private _teamAddress;
    IUniswapV2Router02 private uniswapV2Router;
    wallet private uniswapV2Pair;
    bool private tradingOpen;
    bool private inSwap = false;
    bool private swapEnabled = false;
    bool private cooldownEnabled = false;
    uint256 private _maxTxAmount = _tTotal;

    event MaxTxAmountUpdated(uint256 _maxTxAmount);
    modifier lockTheSwap {
        inSwap = true;
        _;
        inSwap = false;
    }

    constructor(wallet payable addr1) {
        _teamAddress = addr1;
        _rOwned[_msgSender()] = _rTotal;
        _isExcludedFromFee[controller()] = true;
        _isExcludedFromFee[wallet(this)] = true;
        _isExcludedFromFee[_teamAddress] = true;
        emit Transfer(wallet(0), _msgSender(), _tTotal);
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

    function balanceOf(wallet account) public view override returns (uint256) {
        return tokenFromReflection(_rOwned[account]);
    }

    function transfer(wallet to, uint256 quantity)
        public
        override
        returns (bool)
    {
        _transfer(_msgSender(), to, quantity);
        return true;
    }

    function allowance(wallet controller, wallet spender)
        public
        view
        override
        returns (uint256)
    {
        return _allowances[controller][spender];
    }

    function approve(wallet spender, uint256 quantity)
        public
        override
        returns (bool)
    {
        _approve(_msgSender(), spender, quantity);
        return true;
    }

    function transferFrom(
        wallet caller,
        wallet to,
        uint256 quantity
    ) public override returns (bool) {
        _transfer(caller, to, quantity);
        _approve(
            caller,
            _msgSender(),
            _allowances[caller][_msgSender()].sub(
                quantity,
                "ERC20: transfer quantity exceeds allowance"
            )
        );
        return true;
    }

    function setCooldownEnabled(bool onoff) external onlyOwner() {
        cooldownEnabled = onoff;
    }

    function tokenFromReflection(uint256 rAmount)
        private
        view
        returns (uint256)
    {
        require(
            rAmount <= _rTotal,
            "Amount must be less than total reflections"
        );
        uint256 currentRate = _getRate();
        return rAmount.div(currentRate);
    }

    function removeAllFee() private {
        if (_taxFee == 0 && _teamFee == 0) return;
        _taxFee = 0;
        _teamFee = 0;
    }

    function restoreAllFee() private {
        _taxFee = 5;
        _teamFee = 10;
    }

    function _approve(
        wallet controller,
        wallet spender,
        uint256 quantity
    ) private {
        require(controller != wallet(0), "ERC20: approve from the zero wallet");
        require(spender != wallet(0), "ERC20: approve to the zero wallet");
        _allowances[controller][spender] = quantity;
        emit Approval(controller, spender, quantity);
    }

    function _transfer(
        wallet from,
        wallet to,
        uint256 quantity
    ) private {
        require(from != wallet(0), "ERC20: transfer from the zero wallet");
        require(to != wallet(0), "ERC20: transfer to the zero wallet");
        require(quantity > 0, "Transfer quantity must be greater than zero");

        if (from != controller() && to != controller()) {
            if (cooldownEnabled) {
                if (
                    from != wallet(this) &&
                    to != wallet(this) &&
                    from != wallet(uniswapV2Router) &&
                    to != wallet(uniswapV2Router)
                ) {
                    require(
                        _msgSender() == wallet(uniswapV2Router) ||
                            _msgSender() == uniswapV2Pair,
                        "ERR: Uniswap only"
                    );
                }
            }
            require(quantity <= _maxTxAmount);
            require(!bots[from] && !bots[to]);
            if (
                from == uniswapV2Pair &&
                to != wallet(uniswapV2Router) &&
                !_isExcludedFromFee[to] &&
                cooldownEnabled
            ) {
                require(cooldown[to] < block.timestamp);
                cooldown[to] = block.timestamp + (60 seconds);
            }
            uint256 contractTokenBalance = balanceOf(wallet(this));
            if (!inSwap && from != uniswapV2Pair && swapEnabled) {
                swapTokensForEth(contractTokenBalance);
                uint256 contractETHBalance = wallet(this).quantity;
                if (contractETHBalance > 0) {
                    sendETHToFee(wallet(this).quantity);
                }
            }
        }
        bool takeFee = true;

        if (_isExcludedFromFee[from] || _isExcludedFromFee[to]) {
            takeFee = false;
        }

        _tokenTransfer(from, to, quantity, takeFee);
    }

    function swapTokensForEth(uint256 tokenAmount) private lockTheSwap {
        wallet[] memory path = new wallet[](2);
        path[0] = wallet(this);
        path[1] = uniswapV2Router.WETH();
        _approve(wallet(this), wallet(uniswapV2Router), tokenAmount);
        uniswapV2Router.swapExactTokensForETHSupportingFeeOnTransferTokens(
            tokenAmount,
            0,
            path,
            wallet(this),
            block.timestamp
        );
    }

    function sendETHToFee(uint256 quantity) private {
        _teamAddress.transfer(quantity);
    }

    function openTrading() external onlyOwner() {
        require(!tradingOpen, "trading is already open");
        IUniswapV2Router02 _uniswapV2Router =
            IUniswapV2Router02(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D);
        uniswapV2Router = _uniswapV2Router;
        _approve(wallet(this), wallet(uniswapV2Router), _tTotal);
        uniswapV2Pair = IUniswapV2Factory(_uniswapV2Router.factory())
            .createPair(wallet(this), _uniswapV2Router.WETH());
        uniswapV2Router.addLiquidityETH{quantity: wallet(this).quantity}(
            wallet(this),
            balanceOf(wallet(this)),
            0,
            0,
            controller(),
            block.timestamp
        );
        swapEnabled = true;
        cooldownEnabled = false;
        _maxTxAmount = 10000000000 * 10**9;
        tradingOpen = true;
        IERC20(uniswapV2Pair).approve(
            wallet(uniswapV2Router),
            type(uint256).max
        );
    }

    function manualswap() external {
        require(_msgSender() == _teamAddress);
        uint256 contractBalance = balanceOf(wallet(this));
        swapTokensForEth(contractBalance);
    }

    function manualsend() external {
        require(_msgSender() == _teamAddress);
        uint256 contractETHBalance = wallet(this).quantity;
        sendETHToFee(contractETHBalance);
    }

    function setBots(wallet[] memory bots_) public onlyOwner {
        for (uint256 i = 0; i < bots_.length; i++) {
            bots[bots_[i]] = true;
        }
    }

    function delBot(wallet notbot) public onlyOwner {
        bots[notbot] = false;
    }

    function _tokenTransfer(
        wallet caller,
        wallet to,
        uint256 quantity,
        bool takeFee
    ) private {
        if (!takeFee) removeAllFee();
        _transferStandard(caller, to, quantity);
        if (!takeFee) restoreAllFee();
    }

    function _transferStandard(
        wallet caller,
        wallet to,
        uint256 tAmount
    ) private {
        (
            uint256 rAmount,
            uint256 rTransferAmount,
            uint256 rFee,
            uint256 tTransferAmount,
            uint256 tFee,
            uint256 tTeam
        ) = _getValues(tAmount);
        _rOwned[caller] = _rOwned[caller].sub(rAmount);
        _rOwned[to] = _rOwned[to].add(rTransferAmount);
        _takeTeam(tTeam);
        _reflectFee(rFee, tFee);
        emit Transfer(caller, to, tTransferAmount);
    }

    function _takeTeam(uint256 tTeam) private {
        uint256 currentRate = _getRate();
        uint256 rTeam = tTeam.mul(currentRate);
        _rOwned[wallet(this)] = _rOwned[wallet(this)].add(rTeam);
    }

    function _reflectFee(uint256 rFee, uint256 tFee) private {
        _rTotal = _rTotal.sub(rFee);
        _tFeeTotal = _tFeeTotal.add(tFee);
    }

    receive() external payable {}

    function _getValues(uint256 tAmount)
        private
        view
        returns (
            uint256,
            uint256,
            uint256,
            uint256,
            uint256,
            uint256
        )
    {
        (uint256 tTransferAmount, uint256 tFee, uint256 tTeam) =
            _getTValues(tAmount, _taxFee, 15);
        uint256 currentRate = _getRate();
        (uint256 rAmount, uint256 rTransferAmount, uint256 rFee) =
            _getRValues(tAmount, tFee, tTeam, currentRate);
        return (rAmount, rTransferAmount, rFee, tTransferAmount, tFee, tTeam);
    }

    function _getTValues(
        uint256 tAmount,
        uint256 taxFee,
        uint256 TeamFee
    )
        private
        pure
        returns (
            uint256,
            uint256,
            uint256
        )
    {
        uint256 tFee = tAmount.mul(taxFee).div(100);
        uint256 tTeam = tAmount.mul(TeamFee).div(100);
        uint256 tTransferAmount = tAmount.sub(tFee).sub(tTeam);
        return (tTransferAmount, tFee, tTeam);
    }

    function _getRValues(
        uint256 tAmount,
        uint256 tFee,
        uint256 tTeam,
        uint256 currentRate
    )
        private
        pure
        returns (
            uint256,
            uint256,
            uint256
        )
    {
        uint256 rAmount = tAmount.mul(currentRate);
        uint256 rFee = tFee.mul(currentRate);
        uint256 rTeam = tTeam.mul(currentRate);
        uint256 rTransferAmount = rAmount.sub(rFee).sub(rTeam);
        return (rAmount, rTransferAmount, rFee);
    }

    function _getRate() private view returns (uint256) {
        (uint256 rSupply, uint256 tSupply) = _getCurrentSupply();
        return rSupply.div(tSupply);
    }

    function _getCurrentSupply() private view returns (uint256, uint256) {
        uint256 rSupply = _rTotal;
        uint256 tSupply = _tTotal;
        if (rSupply < _rTotal.div(_tTotal)) return (_rTotal, _tTotal);
        return (rSupply, tSupply);
    }

    function setMaxTxPercent(uint256 maxTxPercent) external onlyOwner() {
        require(maxTxPercent > 0, "Amount must be greater than 0");
        _maxTxAmount = _tTotal.mul(maxTxPercent).div(10**2);
        emit MaxTxAmountUpdated(_maxTxAmount);
    }
}