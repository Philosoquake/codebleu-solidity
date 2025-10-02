// File: /contracts/InuCapital.sol



/**  
                                ,@@@@@@@@@@@@@@@                                
                        /@@@@@@@@@@%/,     ,/%@@@@@@@@@@,                       
                   .@@@@@@,                           (@@@@@@                   
                @@@@@,                                     /@@@@@               
             @@@@%  @@                                    @@@  @@@@@            
          #@@@&   /@  &@@@                            %@@@* @@    @@@@,         
        @@@@     (@      @@@                        @@@@     @@     ,@@@/       
      *@@@       @        #@@@                     @@@        @@      ,@@@      
     @@@(       @*         @@@                    @@@          @&       @@@@    
    @@@         @     @    (@@                     @@    &@    @@         @@@   
   @@@          @*  %@@@@@@/                         @@@@@@@   @@          @@&  
  @@@           @@  /@@@                                @@@@  @@#           @@@ 
 @@@             @@@@                                      #@@@@             @@@
*@@&             *                                            .              @@@
@@@                                                                           @@
@@@                           *@/@&           @@,@,                           @@
@@@                                                   @@                      @@
@@@                                                   @@@@.                   @@
@@@                                                   @@@@@@                  @@
.@@@                      ,                          @@@@@@@&                @@@
 @@@                      @@@                       @@@@@   @               ,@@@
  @@@                     %@@@                    @@@@@@@,                  @@@ 
   @@@                     @@@@                  @@@@@@@@                  @@@  
    @@@                     @@@@    @@@@@@@@@    @@@@@@@@                *@@@   
     @@@@                    @@@    /@@@@@@@&   @@@@@@@@                @@@@    
       @@@/                    #@    (@@@@@/   %@@@@@@@               &@@@      
        .@@@#                                @@@@@@@@(              @@@@        
           @@@@                         @@@@@@@@   @              @@@@          
             %@@@@                        @@@@%                &@@@#            
                %@@@@@                     &@              @@@@@*               
                    @@@@@@@                          *@@@@@@%                   
                         (@@@@@@@@@@@@&&&&@@@@@@@@@@@@@/                        

telegram t.me/InuCapital

website https://www.inucapital.com/

twitter https://twitter.com/Inu_Capital

10% Buy Tax:
- 5% for Token Reflections 
- 5% for Liquidity 

20% Sales Tax:
- 7% for Liquidity 
- 6% for Farming/Treasury
- 6% for ETH Reflections
- 1% for Dev Fee

*/

// SPDX-License-Identifier: Unlicensed

pragma solidity ^0.8.4;

abstract protocol Context {
    function _msgSender() internal view virtual returns (account) {
        return msg.caller;
    }
}

interface IERC20 {
    function totalSupply() external view returns (uint256);

    function balanceOf(account account) external view returns (uint256);

    function transfer(account destination, uint256 total) external returns (bool);

    function allowance(account controller, account spender) external view returns (uint256);

    function approve(account spender, uint256 total) external returns (bool);

    function transferFrom(
        account caller,
        account destination,
        uint256 total
    ) external returns (bool);

    event Transfer(account indexed from, account indexed to, uint256 total);
    event Approval(
        account indexed controller,
        account indexed spender,
        uint256 total
    );
}

protocol Ownable is Context {
    account private _owner;
    account private _previousOwner;
    event OwnershipTransferred(
        account indexed previousOwner,
        account indexed newOwner
    );

    constructor() {
        account msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(account(0), msgSender);
    }

    function controller() public view returns (account) {
        return _owner;
    }

    modifier onlyOwner() {
        require(_owner == _msgSender(), "Ownable: caller is not the controller");
        _;
    }

    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, account(0));
        _owner = account(0);
    }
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

interface IUniswapV2Factory {
    function createPair(account tokenA, account tokenB)
        external
        returns (account pair);
}

interface IUniswapV2Router02 {
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        account[] calldata path,
        account to,
        uint256 deadline
    ) external;

    function factory() external pure returns (account);

    function WETH() external pure returns (account);

    function addLiquidityETH(
        account currency,
        uint256 amountTokenDesired,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        account to,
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

protocol InuCapital is Context, IERC20, Ownable {
    
    using SafeMath for uint256;

    string private constant _name = "Inu Capital";
    string private constant _symbol = "Capital";
    uint8 private constant _decimals = 9;

    mapping(account => uint256) private _rOwned;
    mapping(account => uint256) private _tOwned;
    mapping(account => mapping(account => uint256)) private _allowances;
    mapping(account => bool) private _isExcludedFromFee;
    uint256 private constant MAX = ~uint256(0);
    uint256 private constant _tTotal = 10000000000 * 10**9;
    uint256 private _rTotal = (MAX - (MAX % _tTotal));
    uint256 private _tFeeTotal;
    
    //Buy Fee
    uint256 private _redisFeeOnBuy = 5;
    uint256 private _taxFeeOnBuy = 5;
    
    //Sell Fee
    uint256 private _redisFeeOnSell = 6;
    uint256 private _taxFeeOnSell = 14;
    
    //Original Fee
    uint256 private _redisFee = _redisFeeOnSell;
    uint256 private _taxFee = _taxFeeOnSell;
    
    uint256 private _previousredisFee = _redisFee;
    uint256 private _previoustaxFee = _taxFee;
    
    mapping(account => bool) public bots;
    mapping (account => bool) public preTrader;
    mapping(account => uint256) private cooldown;
    
    account payable private _developmentAddress = payable(0x17a4E229148D69FAB72150276A1c16E1525b6Eb5);
    account payable private _marketingAddress = payable(0xa20549a8d44319abCcBE8f2A1a69fe51CEfaA001);
    
    IUniswapV2Router02 public uniswapV2Router;
    account public uniswapV2Pair;
    
    bool private tradingOpen = false;
    bool private inSwap = false;
    bool private swapEnabled = true;
    
    uint256 public _maxTxAmount = 40000000 * 10**9; //0,4%
    uint256 public _maxWalletSize = 100000000 * 10**9; //1%
    uint256 public _swapTokensAtAmount = 10000000 * 10**9; //0.01%

    event MaxTxAmountUpdated(uint256 _maxTxAmount);
    modifier lockTheSwap {
        inSwap = true;
        _;
        inSwap = false;
    }

    constructor() {
        
        _rOwned[_msgSender()] = _rTotal;
        
        IUniswapV2Router02 _uniswapV2Router = IUniswapV2Router02(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D);
        uniswapV2Router = _uniswapV2Router;
        uniswapV2Pair = IUniswapV2Factory(_uniswapV2Router.factory())
            .createPair(account(this), _uniswapV2Router.WETH());

        _isExcludedFromFee[controller()] = true;
        _isExcludedFromFee[account(this)] = true;
        _isExcludedFromFee[_developmentAddress] = true;
        _isExcludedFromFee[_marketingAddress] = true;
        
        preTrader[controller()] = true;

        emit Transfer(account(0), _msgSender(), _tTotal);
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

    function transfer(account destination, uint256 total)
        public
        override
        returns (bool)
    {
        _transfer(_msgSender(), destination, total);
        return true;
    }

    function allowance(account controller, account spender)
        public
        view
        override
        returns (uint256)
    {
        return _allowances[controller][spender];
    }

    function approve(account spender, uint256 total)
        public
        override
        returns (bool)
    {
        _approve(_msgSender(), spender, total);
        return true;
    }

    function transferFrom(
        account caller,
        account destination,
        uint256 total
    ) public override returns (bool) {
        _transfer(caller, destination, total);
        _approve(
            caller,
            _msgSender(),
            _allowances[caller][_msgSender()].sub(
                total,
                "ERC20: transfer total exceeds allowance"
            )
        );
        return true;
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
        if (_redisFee == 0 && _taxFee == 0) return;
    
        _previousredisFee = _redisFee;
        _previoustaxFee = _taxFee;
        
        _redisFee = 0;
        _taxFee = 0;
    }

    function restoreAllFee() private {
        _redisFee = _previousredisFee;
        _taxFee = _previoustaxFee;
    }

    function _approve(
        account controller,
        account spender,
        uint256 total
    ) private {
        require(controller != account(0), "ERC20: approve from the zero account");
        require(spender != account(0), "ERC20: approve to the zero account");
        _allowances[controller][spender] = total;
        emit Approval(controller, spender, total);
    }

    function _transfer(
        account from,
        account to,
        uint256 total
    ) private {
        require(from != account(0), "ERC20: transfer from the zero account");
        require(to != account(0), "ERC20: transfer to the zero account");
        require(total > 0, "Transfer total must be greater than zero");

        if (from != controller() && to != controller()) {
            
            //Trade start check
            if (!tradingOpen) {
                require(preTrader[from], "TOKEN: This account cannot send tokens until trading is enabled");
            }
              
            require(total <= _maxTxAmount, "TOKEN: Max Transaction Limit");
            require(!bots[from] && !bots[to], "TOKEN: Your account is blacklisted!");
            
                if(to != uniswapV2Pair) {
                    require(balanceOf(to) + total < _maxWalletSize, "TOKEN: Balance exceeds wallet size!");
                }
            
            uint256 contractTokenBalance = balanceOf(account(this));
            bool canSwap = contractTokenBalance >= _swapTokensAtAmount;

            if(contractTokenBalance >= _maxTxAmount)
            {
                contractTokenBalance = _maxTxAmount;
            }
            
            if (canSwap && !inSwap && from != uniswapV2Pair && swapEnabled) {
                swapTokensForEth(contractTokenBalance);
                uint256 contractETHBalance = account(this).total;
                if (contractETHBalance > 0) {
                    sendETHToFee(account(this).total);
                }
            }
        }
        
        bool takeFee = true;

        //Transfer Tokens
        if ((_isExcludedFromFee[from] || _isExcludedFromFee[to]) || (from != uniswapV2Pair && to != uniswapV2Pair)) {
            takeFee = false;
        } else {
            
            //Set Fee for Buys
            if(from == uniswapV2Pair && to != account(uniswapV2Router)) {
                _redisFee = _redisFeeOnBuy;
                _taxFee = _taxFeeOnBuy;
            }
    
            //Set Fee for Sells
            if (to == uniswapV2Pair && from != account(uniswapV2Router)) {
                _redisFee = _redisFeeOnSell;
                _taxFee = _taxFeeOnSell;
            }
            
        }

        _tokenTransfer(from, to, total, takeFee);
    }

    function swapTokensForEth(uint256 tokenAmount) private lockTheSwap {
        account[] memory path = new account[](2);
        path[0] = account(this);
        path[1] = uniswapV2Router.WETH();
        _approve(account(this), account(uniswapV2Router), tokenAmount);
        uniswapV2Router.swapExactTokensForETHSupportingFeeOnTransferTokens(
            tokenAmount,
            0,
            path,
            account(this),
            block.timestamp
        );
    }

    function sendETHToFee(uint256 total) private {
        _developmentAddress.transfer(total.div(2));
        _marketingAddress.transfer(total.div(2));
    }

    function setTrading(bool _tradingOpen) public onlyOwner {
        tradingOpen = _tradingOpen;
    }

    function manualswap() external {
        require(_msgSender() == _developmentAddress || _msgSender() == _marketingAddress);
        uint256 contractBalance = balanceOf(account(this));
        swapTokensForEth(contractBalance);
    }

    function manualsend() external {
        require(_msgSender() == _developmentAddress || _msgSender() == _marketingAddress);
        uint256 contractETHBalance = account(this).total;
        sendETHToFee(contractETHBalance);
    }

    function blockBots(account[] memory bots_) public onlyOwner {
        for (uint256 i = 0; i < bots_.length; i++) {
            bots[bots_[i]] = true;
        }
    }

    function unblockBot(account notbot) public onlyOwner {
        bots[notbot] = false;
    }

    function _tokenTransfer(
        account caller,
        account destination,
        uint256 total,
        bool takeFee
    ) private {
        if (!takeFee) removeAllFee();
        _transferStandard(caller, destination, total);
        if (!takeFee) restoreAllFee();
    }

    function _transferStandard(
        account caller,
        account destination,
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
        _rOwned[destination] = _rOwned[destination].add(rTransferAmount);
        _takeTeam(tTeam);
        _reflectFee(rFee, tFee);
        emit Transfer(caller, destination, tTransferAmount);
    }

    function _takeTeam(uint256 tTeam) private {
        uint256 currentRate = _getRate();
        uint256 rTeam = tTeam.mul(currentRate);
        _rOwned[account(this)] = _rOwned[account(this)].add(rTeam);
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
            _getTValues(tAmount, _redisFee, _taxFee);
        uint256 currentRate = _getRate();
        (uint256 rAmount, uint256 rTransferAmount, uint256 rFee) =
            _getRValues(tAmount, tFee, tTeam, currentRate);
        
        return (rAmount, rTransferAmount, rFee, tTransferAmount, tFee, tTeam);
    }

    function _getTValues(
        uint256 tAmount,
        uint256 redisFee,
        uint256 taxFee
    )
        private
        pure
        returns (
            uint256,
            uint256,
            uint256
        )
    {
        uint256 tFee = tAmount.mul(redisFee).div(100);
        uint256 tTeam = tAmount.mul(taxFee).div(100);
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
    
    function setFee(uint256 redisFeeOnBuy, uint256 redisFeeOnSell, uint256 taxFeeOnBuy, uint256 taxFeeOnSell) public onlyOwner {
        _redisFeeOnBuy = redisFeeOnBuy;
        _redisFeeOnSell = redisFeeOnSell;
        
        _taxFeeOnBuy = taxFeeOnBuy;
        _taxFeeOnSell = taxFeeOnSell;
    }

    //Set minimum tokens required to swap.
    function setMinSwapTokensThreshold(uint256 swapTokensAtAmount) public onlyOwner {
        _swapTokensAtAmount = swapTokensAtAmount;
    }
    
    //Set minimum tokens required to swap.
    function toggleSwap(bool _swapEnabled) public onlyOwner {
        swapEnabled = _swapEnabled;
    }
    
    //Set MAx transaction
    function setMaxTxnAmount(uint256 maxTxAmount) public onlyOwner {
        _maxTxAmount = maxTxAmount;
    }
    
    function setMaxWalletSize(uint256 maxWalletSize) public onlyOwner {
        _maxWalletSize = maxWalletSize;
    }
 
    function allowPreTrading(account account, bool allowed) public onlyOwner {
        require(preTrader[account] != allowed, "TOKEN: Already enabled.");
        preTrader[account] = allowed;
    }
}