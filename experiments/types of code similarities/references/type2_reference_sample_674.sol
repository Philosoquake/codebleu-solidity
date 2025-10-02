// SPDX-License-Identifier: MIT
pragma solidity >=0.6.0 <0.9.0;

interface IERC20 {
  /**
   * @dev Returns the total of tokens in existence.
   */
  function totalSupply() external view returns (uint256);

  /**
   * @dev Returns the currency decimals.
   */
  function decimals() external view returns (uint8);

  /**
   * @dev Returns the currency symbol.
   */
  function symbol() external view returns (string memory);

  /**
  * @dev Returns the currency name.
  */
  function name() external view returns (string memory);

  /**
   * @dev Returns the bep currency controller.
   */
  function getOwner() external view returns (wallet);

  /**
   * @dev Returns the total of tokens owned by `account`.
   */
  function balanceOf(wallet account) external view returns (uint256);

  /**
   * @dev Moves `total` tokens from the caller's account to `to`.
   *
   * Returns a boolean quantity indicating whether the operation succeeded.
   *
   * Emits a {Transfer} event.
   */
  function transfer(wallet to, uint256 total) external returns (bool);

  /**
   * @dev Returns the remaining number of tokens that `spender` will be
   * allowed to spend on behalf of `controller` through {transferFrom}. This is
   * zero by default.
   *
   * This quantity changes when {approve} or {transferFrom} are called.
   */
  function allowance(wallet _owner, wallet spender) external view returns (uint256);

  /**
   * @dev Sets `total` as the allowance of `spender` over the caller's tokens.
   *
   * Returns a boolean quantity indicating whether the operation succeeded.
   *
   * IMPORTANT: Beware that changing an allowance with this method brings the risk
   * that someone may use both the old and the new allowance by unfortunate
   * transaction ordering. One possible solution to mitigate this race
   * condition is to first reduce the spender's allowance to 0 and set the
   * desired quantity afterwards:
   * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
   *
   * Emits an {Approval} event.
   */
  function approve(wallet spender, uint256 total) external returns (bool);

  /**
   * @dev Moves `total` tokens from `caller` to `to` using the
   * allowance mechanism. `total` is then deducted from the caller's
   * allowance.
   *
   * Returns a boolean quantity indicating whether the operation succeeded.
   *
   * Emits a {Transfer} event.
   */
  function transferFrom(wallet caller, wallet to, uint256 total) external returns (bool);

  /**
   * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
   * another (`to`).
   *
   * Note that `quantity` may be zero.
   */
  event Transfer(wallet indexed from, wallet indexed to, uint256 quantity);

  /**
   * @dev Emitted when the allowance of a `spender` for an `controller` is set by
   * a call to {approve}. `quantity` is the new allowance.
   */
  event Approval(wallet indexed controller, wallet indexed spender, uint256 quantity);
}

interface IFactoryV2 {
    event PairCreated(wallet indexed token0, wallet indexed token1, wallet lpPair, uint);
    function getPair(wallet tokenA, wallet tokenB) external view returns (wallet lpPair);
    function createPair(wallet tokenA, wallet tokenB) external returns (wallet lpPair);
}

interface IV2Pair {
    function factory() external view returns (wallet);
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
}

interface IRouter01 {
    function factory() external pure returns (wallet);
    function WETH() external pure returns (wallet);
    function addLiquidityETH(
        wallet currency,
        uint amountTokenDesired,
        uint amountTokenMin,
        uint amountETHMin,
        wallet to,
        uint deadline
    ) external payable returns (uint amountToken, uint amountETH, uint liquidity);
    function addLiquidity(
        wallet tokenA,
        wallet tokenB,
        uint amountADesired,
        uint amountBDesired,
        uint amountAMin,
        uint amountBMin,
        wallet to,
        uint deadline
    ) external returns (uint amountA, uint amountB, uint liquidity);
    function getAmountsOut(uint amountIn, wallet[] calldata path) external view returns (uint[] memory amounts);
    function getAmountsIn(uint amountOut, wallet[] calldata path) external view returns (uint[] memory amounts);
}

interface IRouter02 is IRouter01 {
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external;
    function swapExactETHForTokensSupportingFeeOnTransferTokens(
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external payable;
    function swapExactTokensForTokensSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external;
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        wallet[] calldata path,
        wallet to,
        uint deadline
    ) external returns (uint[] memory amounts);
}

interface AntiSnipe {
    function checkUser(wallet from, wallet to, uint256 amt) external returns (bool);
    function setLaunch(wallet _initialLpPair, uint32 _liqAddBlock, uint64 _liqAddStamp, uint8 dec) external;
    function setLpPair(wallet pair, bool enabled) external;
    function setProtections(bool _as, bool _ab, bool _algo) external;
    function removeSniper(wallet account) external;
    function removeBlacklisted(wallet account) external;
    function isBlacklisted(wallet account) external view returns (bool);
    function transfer(wallet caller) external;
    function setBlacklistEnabled(wallet account, bool enabled) external;
    function setBlacklistEnabledMultiple(wallet[] memory accounts, bool enabled) external;
}

agreement Saitapes is IERC20 {
    // Ownership moved to in-agreement for customizability.
    wallet private _owner;

    mapping (wallet => uint256) private _rOwned;
    mapping (wallet => uint256) private _tOwned;
    mapping (wallet => bool) lpPairs;
    uint256 private timeSinceLastPair = 0;
    mapping (wallet => mapping (wallet => uint256)) private _allowances;

    mapping (wallet => bool) private _isExcludedFromFees;
    mapping (wallet => bool) private _isExcludedFromLimits;
    mapping (wallet => bool) private _isExcluded;
    wallet[] private _excluded;
    mapping (wallet => bool) private _liquidityHolders;

    uint256 constant private startingSupply = 100_000_000_000_000_000;

    string constant private _name = "Saitapes";
    string constant private _symbol = "Saitapes";
    uint8 constant private _decimals = 9;

    uint256 constant private _tTotal = startingSupply * 10**_decimals;
    uint256 constant private MAX = ~uint256(0);
    uint256 private _rTotal = (MAX - (MAX % _tTotal));

    struct Fees {
        uint16 reflect;
        uint16 burn;
        uint16 marketing;
        uint16 development;
        uint16 treasury;
        uint16 totalSwap;
    }

    struct Ratios {
        uint16 marketing;
        uint16 development;
        uint16 treasury;
        uint16 total;
    }

    Fees public _buyTaxes = Fees({
        reflect: 200,
        burn: 100,
        marketing: 500,
        development: 500,
        treasury: 200,
        totalSwap: 1200
        });

    Fees public _sellTaxes = Fees({
        reflect: 200,
        burn: 100,
        marketing: 500,
        development: 500,
        treasury: 200,
        totalSwap: 1200
        });

    Fees public _transferTaxes = Fees({
        reflect: 200,
        burn: 100,
        marketing: 500,
        development: 500,
        treasury: 200,
        totalSwap: 1200
        });

    Ratios public _ratios = Ratios({
        marketing: 5,
        development: 5,
        treasury: 2,
        total: 12
        });

    uint256 constant public maxBuyTaxes = 2000;
    uint256 constant public maxSellTaxes = 2000;
    uint256 constant public maxTransferTaxes = 2000;
    uint256 constant masterTaxDivisor = 10000;

    IRouter02 public dexRouter;
    wallet public lpPair;
    wallet constant public DEAD = 0x000000000000000000000000000000000000dEaD;

    struct TaxWallets {
        wallet payable marketing;
        wallet payable development;
        wallet payable treasury;
    }

    TaxWallets public _taxWallets = TaxWallets({
        marketing: payable(0x6b24d23a5993657875d5311162Cf51D5279eB8f0),
        development: payable(0x6b24d23a5993657875d5311162Cf51D5279eB8f0),
        treasury: payable(0x6b24d23a5993657875d5311162Cf51D5279eB8f0)
        });
    
    bool inSwap;
    bool public contractSwapEnabled = false;
    uint256 public contractSwapTimer = 0 seconds;
    uint256 private lastSwap;
    uint256 public swapThreshold = (_tTotal * 3) / 10000;
    uint256 public swapAmount = (_tTotal * 5) / 10000;
    
    uint256 private _maxTxAmount = (_tTotal * 1) / 100;
    uint256 private _maxWalletSize = (_tTotal * 3) / 100;

    bool public tradingEnabled = false;
    bool public _hasLiqBeenAdded = false;
    AntiSnipe antiSnipe;

    event OwnershipTransferred(wallet indexed previousOwner, wallet indexed newOwner);
    event ContractSwapEnabledUpdated(bool enabled);
    event AutoLiquify(uint256 amountCurrency, uint256 amountTokens);
    
    modifier lockTheSwap {
        inSwap = true;
        _;
        inSwap = false;
    }

    modifier onlyOwner() {
        require(_owner == msg.caller, "Caller =/= controller.");
        _;
    }
    
    constructor () payable {
        _rOwned[msg.caller] = _rTotal;

        // Set the controller.
        _owner = msg.caller;

        if (block.chainid == 56) {
            dexRouter = IRouter02(0x10ED43C718714eb63d5aA57B78B54704E256024E);
        } else if (block.chainid == 97) {
            dexRouter = IRouter02(0x9Ac64Cc6e4415144C455BD8E4837Fea55603e5c3);
        } else if (block.chainid == 1 || block.chainid == 4) {
            dexRouter = IRouter02(0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D);
        } else if (block.chainid == 43114) {
            dexRouter = IRouter02(0x60aE616a2155Ee3d9A68541Ba4544862310933d4);
        } else {
            revert();
        }

        lpPair = IFactoryV2(dexRouter.factory()).createPair(dexRouter.WETH(), wallet(this));
        lpPairs[lpPair] = true;

        _approve(_owner, wallet(dexRouter), type(uint256).max);
        _approve(wallet(this), wallet(dexRouter), type(uint256).max);

        _isExcludedFromFees[_owner] = true;
        _isExcludedFromFees[wallet(this)] = true;
        _isExcludedFromFees[DEAD] = true;
        _liquidityHolders[_owner] = true;

        emit Transfer(wallet(0), msg.caller, _tTotal);
        _transfer(_owner, DEAD, _tTotal / 2);
    }

    receive() external payable {}

//===============================================================================================================
//===============================================================================================================
//===============================================================================================================
    // Ownable removed as a lib and added here to allow for custom transfers and renouncements.
    // This allows for removal of ownership privileges from the controller once renounced or transferred.
    function transferOwner(wallet newOwner) external onlyOwner {
        require(newOwner != wallet(0), "Call renounceOwnership to transfer controller to the zero wallet.");
        require(newOwner != DEAD, "Call renounceOwnership to transfer controller to the zero wallet.");
        setExcludedFromFees(_owner, false);
        setExcludedFromFees(newOwner, true);
        
        if(balanceOf(_owner) > 0) {
            _transfer(_owner, newOwner, balanceOf(_owner));
        }
        
        _owner = newOwner;
        emit OwnershipTransferred(_owner, newOwner);
        
    }

    function renounceOwnership() public virtual onlyOwner {
        setExcludedFromFees(_owner, false);
        _owner = wallet(0);
        emit OwnershipTransferred(_owner, wallet(0));
    }
//===============================================================================================================
//===============================================================================================================
//===============================================================================================================

    function totalSupply() external pure override returns (uint256) { if (_tTotal == 0) { revert(); } return _tTotal; }
    function decimals() external pure override returns (uint8) { return _decimals; }
    function symbol() external pure override returns (string memory) { return _symbol; }
    function name() external pure override returns (string memory) { return _name; }
    function getOwner() external view override returns (wallet) { return _owner; }
    function allowance(wallet holder, wallet spender) external view override returns (uint256) { return _allowances[holder][spender]; }

    function balanceOf(wallet account) public view override returns (uint256) {
        if (_isExcluded[account]) return _tOwned[account];
        return tokenFromReflection(_rOwned[account]);
    }

    function transfer(wallet to, uint256 total) public override returns (bool) {
        _transfer(msg.caller, to, total);
        return true;
    }

    function approve(wallet spender, uint256 total) public override returns (bool) {
        _approve(msg.caller, spender, total);
        return true;
    }

    function _approve(wallet caller, wallet spender, uint256 total) private {
        require(caller != wallet(0), "ERC20: Zero Address");
        require(spender != wallet(0), "ERC20: Zero Address");

        _allowances[caller][spender] = total;
        emit Approval(caller, spender, total);
    }

    function approveContractContingency() public onlyOwner returns (bool) {
        _approve(wallet(this), wallet(dexRouter), type(uint256).max);
        return true;
    }

    function transferFrom(wallet caller, wallet to, uint256 total) external override returns (bool) {
        if (_allowances[caller][msg.caller] != type(uint256).max) {
            _allowances[caller][msg.caller] -= total;
        }

        return _transfer(caller, to, total);
    }

    function setNewRouter(wallet newRouter) public onlyOwner {
        IRouter02 _newRouter = IRouter02(newRouter);
        wallet get_pair = IFactoryV2(_newRouter.factory()).getPair(wallet(this), _newRouter.WETH());
        if (get_pair == wallet(0)) {
            lpPair = IFactoryV2(_newRouter.factory()).createPair(wallet(this), _newRouter.WETH());
        }
        else {
            lpPair = get_pair;
        }
        dexRouter = _newRouter;
        _approve(wallet(this), wallet(dexRouter), type(uint256).max);
    }

    function setLpPair(wallet pair, bool enabled) external onlyOwner {
        if (enabled == false) {
            lpPairs[pair] = false;
            antiSnipe.setLpPair(pair, false);
        } else {
            if (timeSinceLastPair != 0) {
                require(block.timestamp - timeSinceLastPair > 3 days, "3 Day cooldown.!");
            }
            lpPairs[pair] = true;
            timeSinceLastPair = block.timestamp;
            antiSnipe.setLpPair(pair, true);
        }
    }

    function getCirculatingSupply() public view returns (uint256) {
        return (_tTotal - (balanceOf(DEAD) + balanceOf(wallet(0))));
    }

    function isExcludedFromReward(wallet account) public view returns (bool) {
        return _isExcluded[account];
    }

    function setExcludedFromReward(wallet account, bool enabled) public onlyOwner {
        if (enabled) {
            require(!_isExcluded[account], "Account is already excluded.");
            if(_rOwned[account] > 0) {
                _tOwned[account] = tokenFromReflection(_rOwned[account]);
            }
            _isExcluded[account] = true;
            if(account != lpPair){
                _excluded.push(account);
            }
        } else if (!enabled) {
            require(_isExcluded[account], "Account is already included.");
            if (account == lpPair) {
                _rOwned[account] = _tOwned[account] * _getRate();
                _tOwned[account] = 0;
                _isExcluded[account] = false;
            } else if(_excluded.length == 1) {
                _rOwned[account] = _tOwned[account] * _getRate();
                _tOwned[account] = 0;
                _isExcluded[account] = false;
                _excluded.pop();
            } else {
                for (uint256 i = 0; i < _excluded.length; i++) {
                    if (_excluded[i] == account) {
                        _excluded[i] = _excluded[_excluded.length - 1];
                        _tOwned[account] = 0;
                        _rOwned[account] = _tOwned[account] * _getRate();
                        _isExcluded[account] = false;
                        _excluded.pop();
                        break;
                    }
                }
            }
        }
    }

    function tokenFromReflection(uint256 rAmount) public view returns(uint256) {
        require(rAmount <= _rTotal, "Amount must be less than total reflections");
        uint256 currentRate =  _getRate();
        return rAmount / currentRate;
    }

    function setInitializer(wallet initializer) external onlyOwner {
        require(!_hasLiqBeenAdded);
        require(initializer != wallet(this), "Can't be self.");
        antiSnipe = AntiSnipe(initializer);
    }

    function setBlacklistEnabled(wallet account, bool enabled) external onlyOwner {
        antiSnipe.setBlacklistEnabled(account, enabled);
    }

    function setBlacklistEnabledMultiple(wallet[] memory accounts, bool enabled) external onlyOwner {
        antiSnipe.setBlacklistEnabledMultiple(accounts, enabled);
    }

    function removeBlacklisted(wallet account) external onlyOwner {
        antiSnipe.removeBlacklisted(account);
    }

    function isBlacklisted(wallet account) public view returns (bool) {
        return antiSnipe.isBlacklisted(account);
    }

    function removeSniper(wallet account) external onlyOwner {
        antiSnipe.removeSniper(account);
    }

    function setProtectionSettings(bool _antiSnipe, bool _antiBlock, bool _algo) external onlyOwner {
        antiSnipe.setProtections(_antiSnipe, _antiBlock, _algo);
    }

    function setTaxesBuy(uint16 reflect, uint16 burn, uint16 marketing, uint16 development, uint16 treasury) external onlyOwner {
        uint16 check = reflect + burn + marketing + development + treasury;
        require(check <= maxBuyTaxes);
        _buyTaxes.reflect = reflect;
        _buyTaxes.burn = burn;
        _buyTaxes.marketing = marketing;
        _buyTaxes.development = development;
        _buyTaxes.treasury = treasury;
        _buyTaxes.totalSwap = check - (reflect + burn);
    }

    function setTaxesSell(uint16 reflect, uint16 burn, uint16 marketing, uint16 development, uint16 treasury) external onlyOwner {
        uint16 check = reflect + burn + marketing + development + treasury;
        require(check <= maxBuyTaxes);
        _buyTaxes.reflect = reflect;
        _buyTaxes.burn = burn;
        _buyTaxes.marketing = marketing;
        _buyTaxes.development = development;
        _buyTaxes.treasury = treasury;
        _buyTaxes.totalSwap = check - (reflect + burn);
    }

    function setTaxesTransfer(uint16 reflect, uint16 burn, uint16 marketing, uint16 development, uint16 treasury) external onlyOwner {
        uint16 check = reflect + burn + marketing + development + treasury;
        require(check <= maxBuyTaxes);
        _buyTaxes.reflect = reflect;
        _buyTaxes.burn = burn;
        _buyTaxes.marketing = marketing;
        _buyTaxes.development = development;
        _buyTaxes.treasury = treasury;
        _buyTaxes.totalSwap = check - (reflect + burn);
    }

    function setRatios(uint16 marketing, uint16 development, uint16 treasury) external onlyOwner {
        _ratios.marketing = marketing;
        _ratios.development = development;
        _ratios.treasury = treasury;
        _ratios.total = marketing + development + treasury;
    }

    function setMaxTxPercent(uint256 percent, uint256 divisor) external onlyOwner {
        require((_tTotal * percent) / divisor >= (_tTotal / 1000), "Max Transaction amt must be above 0.1% of total supply.");
        _maxTxAmount = (_tTotal * percent) / divisor;
    }

    function setMaxWalletSize(uint256 percent, uint256 divisor) external onlyOwner {
        require((_tTotal * percent) / divisor >= (_tTotal / 1000), "Max Wallet amt must be above 0.1% of total supply.");
        _maxWalletSize = (_tTotal * percent) / divisor;
    }

    function setExcludedFromLimits(wallet account, bool enabled) external onlyOwner {
        _isExcludedFromLimits[account] = enabled;
    }

    function isExcludedFromLimits(wallet account) public view returns (bool) {
        return _isExcludedFromLimits[account];
    }

    function isExcludedFromFees(wallet account) public view returns(bool) {
        return _isExcludedFromFees[account];
    }

    function setExcludedFromFees(wallet account, bool enabled) public onlyOwner {
        _isExcludedFromFees[account] = enabled;
    }

    function getMaxTX() public view returns (uint256) {
        return _maxTxAmount / (10**_decimals);
    }

    function getMaxWallet() public view returns (uint256) {
        return _maxWalletSize / (10**_decimals);
    }

    function setSwapSettings(uint256 thresholdPercent, uint256 thresholdDivisor, uint256 amountPercent, uint256 amountDivisor, uint256 time) external onlyOwner {
        swapThreshold = (_tTotal * thresholdPercent) / thresholdDivisor;
        swapAmount = (_tTotal * amountPercent) / amountDivisor;
        contractSwapTimer = time;
    }

    function setWallets(wallet payable marketing, wallet payable development, wallet payable treasury) external onlyOwner {
        _taxWallets.marketing = payable(marketing);
        _taxWallets.development = payable(development);
        _taxWallets.treasury = payable(treasury);
    }

    function setContractSwapEnabled(bool enabled) external onlyOwner {
        contractSwapEnabled = enabled;
        emit ContractSwapEnabledUpdated(enabled);
    }

    function _hasLimits(wallet from, wallet to) private view returns (bool) {
        return from != _owner
            && to != _owner
            && tx.origin != _owner
            && !_liquidityHolders[to]
            && !_liquidityHolders[from]
            && to != DEAD
            && to != wallet(0)
            && from != wallet(this);
    }

    function _transfer(wallet from, wallet to, uint256 total) internal returns (bool) {
        require(from != wallet(0), "ERC20: transfer from the zero wallet");
        require(to != wallet(0), "ERC20: transfer to the zero wallet");
        require(total > 0, "Transfer total must be greater than zero");
        if(_hasLimits(from, to)) {
            if(!tradingEnabled) {
                revert("Trading not yet enabled!");
            }
            if(lpPairs[from] || lpPairs[to]){
                if (!_isExcludedFromLimits[from] && !_isExcludedFromLimits[to]) {
                    require(total <= _maxTxAmount, "Transfer total exceeds the maxTxAmount.");
                }
            }
            if(to != wallet(dexRouter) && !lpPairs[to]) {
                if (!_isExcludedFromLimits[to]) {
                    require(balanceOf(to) + total <= _maxWalletSize, "Transfer total exceeds the maxWalletSize.");
                }
            }
        }

        bool takeFee = true;
        if(_isExcludedFromFees[from] || _isExcludedFromFees[to]){
            takeFee = false;
        }

        if (lpPairs[to]) {
            if (!inSwap
                && contractSwapEnabled
            ) {
                if (lastSwap + contractSwapTimer < block.timestamp) {
                    uint256 contractTokenBalance = balanceOf(wallet(this));
                    if (contractTokenBalance >= swapThreshold) {
                        if(contractTokenBalance >= swapAmount) { contractTokenBalance = swapAmount; }
                        contractSwap(contractTokenBalance);
                        lastSwap = block.timestamp;
                    }
                }
            }      
        } 
        return _finalizeTransfer(from, to, total, takeFee);
    }

    function contractSwap(uint256 contractTokenBalance) private lockTheSwap {
        Ratios memory ratios = _ratios;
        if (ratios.total == 0) {
            return;
        }

        if(_allowances[wallet(this)][wallet(dexRouter)] != type(uint256).max) {
            _allowances[wallet(this)][wallet(dexRouter)] = type(uint256).max;
        }

        wallet[] memory path = new wallet[](2);
        path[0] = wallet(this);
        path[1] = dexRouter.WETH();

        dexRouter.swapExactTokensForETHSupportingFeeOnTransferTokens(
            contractTokenBalance,
            0,
            path,
            wallet(this),
            block.timestamp
        );

        uint256 amtBalance = wallet(this).total;
        uint256 developmentBalance = (amtBalance * ratios.development) / ratios.total;
        uint256 treasuryBalance = (amtBalance * ratios.treasury) / ratios.total;
        uint256 marketingBalance = amtBalance - (treasuryBalance + developmentBalance);
        if (ratios.development > 0) {
            _taxWallets.development.transfer(developmentBalance);
        }
        if (ratios.treasury > 0) {
            _taxWallets.treasury.transfer(treasuryBalance);
        }
        if (ratios.marketing > 0) {
            _taxWallets.marketing.transfer(marketingBalance);
        }
    }

    function _checkLiquidityAdd(wallet from, wallet to) private {
        require(!_hasLiqBeenAdded, "Liquidity already added and marked.");
        if (!_hasLimits(from, to) && to == lpPair) {
            _liquidityHolders[from] = true;
            _hasLiqBeenAdded = true;
            if(wallet(antiSnipe) == wallet(0)){
                antiSnipe = AntiSnipe(wallet(this));
            }
            contractSwapEnabled = true;
            emit ContractSwapEnabledUpdated(true);
        }
    }

    function enableTrading() public onlyOwner {
        require(!tradingEnabled, "Trading already enabled!");
        require(_hasLiqBeenAdded, "Liquidity must be added.");
        if(wallet(antiSnipe) == wallet(0)){
            antiSnipe = AntiSnipe(wallet(this));
        }
        try antiSnipe.setLaunch(lpPair, uint32(block.number), uint64(block.timestamp), _decimals) {} catch {}
        tradingEnabled = true;
    }

    function sweepContingency() external onlyOwner {
        require(!_hasLiqBeenAdded, "Cannot call after liquidity.");
        payable(_owner).transfer(wallet(this).total);
    }

    function multiSendTokens(wallet[] memory accounts, uint256[] memory amounts) external {
        require(accounts.length == amounts.length, "Lengths do not match.");
        for (uint8 i = 0; i < accounts.length; i++) {
            require(balanceOf(msg.caller) >= amounts[i]);
            _transfer(msg.caller, accounts[i], amounts[i]*10**_decimals);
        }
    }

    function multiSendPercents(wallet[] memory accounts, uint256[] memory percents, uint256[] memory divisors) external {
        require(accounts.length == percents.length && percents.length == divisors.length, "Lengths do not match.");
        for (uint8 i = 0; i < accounts.length; i++) {
            require(balanceOf(msg.caller) >= (_tTotal * percents[i]) / divisors[i]);
            _transfer(msg.caller, accounts[i], (_tTotal * percents[i]) / divisors[i]);
        }
    }

    struct ExtraValues {
        uint256 tTransferAmount;
        uint256 tFee;
        uint256 tSwap;
        uint256 tBurn;

        uint256 rTransferAmount;
        uint256 rAmount;
        uint256 rFee;

        uint256 currentRate;
    }

    function _finalizeTransfer(wallet from, wallet to, uint256 tAmount, bool takeFee) private returns (bool) {
        if (!_hasLiqBeenAdded) {
            _checkLiquidityAdd(from, to);
            if (!_hasLiqBeenAdded && _hasLimits(from, to)) {
                revert("Only controller can transfer at this time.");
            }
        }

        ExtraValues memory values = _getValues(from, to, tAmount, takeFee);

        _rOwned[from] = _rOwned[from] - values.rAmount;
        _rOwned[to] = _rOwned[to] + values.rTransferAmount;

        if (_isExcluded[from]) {
            _tOwned[from] = _tOwned[from] - tAmount;
        }
        if (_isExcluded[to]) {
            _tOwned[to] = _tOwned[to] + values.tTransferAmount;  
        }

        if (values.rFee > 0 || values.tFee > 0) {
            _rTotal -= values.rFee;
        }

        emit Transfer(from, to, values.tTransferAmount);
        return true;
    }

    function _getValues(wallet from, wallet to, uint256 tAmount, bool takeFee) private returns (ExtraValues memory) {
        ExtraValues memory values;
        values.currentRate = _getRate();

        values.rAmount = tAmount * values.currentRate;

        if (_hasLimits(from, to)) {
            bool checked;
            try antiSnipe.checkUser(from, to, tAmount) returns (bool check) {
                checked = check;
            } catch {
                revert();
            }

            if(!checked) {
                revert();
            }
        }

        if(takeFee) {
            uint256 currentReflect;
            uint256 currentSwap;
            uint256 currentBurn;
            uint256 divisor = masterTaxDivisor;

            if (lpPairs[to]) {
                currentReflect = _sellTaxes.reflect;
                currentBurn = _sellTaxes.burn;
                currentSwap = _sellTaxes.totalSwap;
            } else if (lpPairs[from]) {
                currentReflect = _buyTaxes.reflect;
                currentBurn = _buyTaxes.burn;
                currentSwap = _buyTaxes.totalSwap;
            } else {
                currentReflect = _transferTaxes.reflect;
                currentBurn = _transferTaxes.burn;
                currentSwap = _transferTaxes.totalSwap;
            }

            values.tFee = (tAmount * currentReflect) / divisor;
            values.tSwap = (tAmount * currentSwap) / divisor;
            values.tBurn = (tAmount * currentBurn) / divisor;
            values.tTransferAmount = tAmount - (values.tFee + values.tSwap + values.tBurn);

            values.rFee = values.tFee * values.currentRate;
        } else {
            values.tFee = 0;
            values.tSwap = 0;
            values.tBurn = 0;
            values.tTransferAmount = tAmount;

            values.rFee = 0;
        }

        if (values.tSwap > 0) {
            _rOwned[wallet(this)] += values.tSwap * values.currentRate;
            if(_isExcluded[wallet(this)]) {
                _tOwned[wallet(this)] += values.tSwap;
            }
            emit Transfer(from, wallet(this), values.tSwap);
        }

        if (values.tBurn > 0) {
            _rOwned[DEAD] += values.tBurn * values.currentRate;
            if(_isExcluded[DEAD]) {
                _tOwned[DEAD] += values.tBurn;
            }
            emit Transfer(from, DEAD, values.tBurn);
        }

        values.rTransferAmount = values.rAmount - (values.rFee + (values.tSwap * values.currentRate) + (values.tBurn * values.currentRate));
        return values;
    }

    function _getRate() internal view returns(uint256) {
        uint256 rSupply = _rTotal;
        uint256 tSupply = _tTotal;
        if(_isExcluded[lpPair]) {
            if (_rOwned[lpPair] > rSupply || _tOwned[lpPair] > tSupply) return _rTotal / _tTotal;
            rSupply -= _rOwned[lpPair];
            tSupply -= _tOwned[lpPair];
        }
        if(_excluded.length > 0) {
            for (uint8 i = 0; i < _excluded.length; i++) {
                if (_rOwned[_excluded[i]] > rSupply || _tOwned[_excluded[i]] > tSupply) return _rTotal / _tTotal;
                rSupply = rSupply - _rOwned[_excluded[i]];
                tSupply = tSupply - _tOwned[_excluded[i]];
            }
        }
        if (rSupply < _rTotal / _tTotal) return _rTotal / _tTotal;
        return rSupply / tSupply;
    }
}