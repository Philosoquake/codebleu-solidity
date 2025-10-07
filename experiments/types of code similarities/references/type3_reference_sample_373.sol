// File: github/mrkawdy/supermegahyperdoge/supermegahyperdoge.sol



/**
  
  #SuperMegaHyperDoge
  
  #SuperMegaHyperDoge features:
  
   4% fee auto adds to the liquidity pool 
                    &
   6% marketing fee for huge marketing funds 
                    =
                                                   ,:
                                                 ,' |
                                                /   :
                                             --'   /
                                             \/ />/
                                             / /_\
                                          __/   /
                                          )'-. /
                                          ./  :\
                                           /.' '
                                         '/'
                                         +
                                        '
                                      `.
                                  .-"-
                                 (    |
                              . .-'  '.
                             ( (.   )8:
                         .'    / (_  )
                          _. :(.   )8P  `
                      .  (  `-' (  `.   .
                       .  :  (   .a8a)
                      /_`( "a `a. )"'
                  (  (/  .  ' )=='
                 (   (    )  .8"   +
                   (`'8a.( _(   (
                ..-. `8P    ) `  )  +
              -'   (      -ab:  )
            '    _  `    (8P"Ya
          _(    (    )b  -`.  ) +
         ( 8)  ( _.aP" _a   \( \   *
       +  )/    (8P   (88    )  )
          (a:f   "     `"       `
          
  #SuperMegaHyperDoge
  
   @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@@@@@@@@@@@@@@@@@@@@@@%##(@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@@@@@@@@@@@@@@@@@@@%##(((((##@@@@@@@@@@@@@@@@@@@&%#(%%@@@@@@@@@@@@@@@@@@@@@@@@@@
@@@@@@@@@@@@@@@&%%#((((((((#%@@@@@@@@@@@@@@@@@@######(%&(@@@@@@@@@@@@@@@@@@@@@@@
@@@@@@@@@@@@@(#((((((((((((##%#@@@@@@@@@@@@@@@%/#(#%((#(#%@#####%@@@@@@@@@@@@@@@
@@@@@@@@@@##((((((((((((((((##%&@@@%###&&&@@@@&%(((%((((#%((#%(((#%&@@@@@@@@@@@@
@@@@@@@@@%##(((((((((((((((((((#((((((((((((##%(((((((((%((((((#((((##%@@@@@@@@@
@@@@@@@@@%((%(%((((((((((((((((((%(((((((((((((((((((((((#(((((%((((((##@@@@@@@@
@@@@@@@@@##(((((%(((((((((((((((((((((((((((((((((((((#((#(%(((((((((#%#@@@@@@@@
@@@@@@@@@&#%(#(((((##((((((((((((#%(&%(((#((((%&((((((#@@@@#(##%%((((#(#@@@@@@@@
@@@@@@@@@@@%%(((((((((((((((((((((((((((#((((((((((((((((((((##%###((((#(@@@@@@@
@@@@@@@@@@@&%%(((((((((((((((((((((((#&      @(((((((((&  %(((#(%####((##(@@@@@@
@@@@@@@@@@@%%(((((((((((((((((((((((#         /(((((((,     %(((#/###%###%#%@@@@
@@@@@@@@@@@%#(((((((((((((((((((((((/    ,@@   #(((((%   %&  %((%(##############
@@@@@@@@@@%%((((((((((((((((((((((((.         ,((((((#       /((%###############
@@@@@@@@@@%%(((((((((((((((((((((((##         ##((((((*      #((%###############
@@@@@@@@@@%%(((((((((((((((((((((((((%.     %((((((((((#    ,(((#/(#############
@@@@@@@@@@%/##((((((((((#((((((((((((((((((((((((%....#((##(((((#(#//###########
@@@@@@@@@@%%%(((((((((# .......%#((((((((((((&%%&&%%%&&&&&&&&(#%/ ..#,((((((((((
@@@@@@@@@@%#%%(((((% ............... ,(###/...(@@&&&&&&&&%&&&........,,(((((((((
@@@@@@@@@@@&%%%#((#..............................@@%&&&&%@@ ........../,((((((((
@@@@@@@@@@@@@@%%%%.................................#&&&%@.............*,((((((((
@@@@@@@@@@@@@@@@/((...........................   ....... ............,,(((((((((
@@@@@@@@@@@@@@@@@@@%,*.........................@@@@&&&%%,..........,(,/(((((((((
@@@@@@@@@@@@@@@@@@@%,*((//......................,#(@%&/........./(/*((((((((((((
@@@@@@@@@@@@@@@@@@@@@@@@(%%%%%%#* ........................,(/,/////(((((((((((((
@@@@@@@@@@@@@@@@@@@@@@@@/%%%%%%#%%%%%&#./*# .........&#//#######################
@@@@@@@@@@@@@@@@@@@@@@@@(%%%%%%#(#&%%%%%(*///,(###%&#%%#,,,,,,,,,,,,,,,,,,,,,,,, 
/**@@@@@@@@@@@@@@@@@@@@@&&%%%%#%(((((((%...........%((@#%%%#,,,,,,,,,,,,,,,,,,,,,,,
@@@@@@@@@@@@@@@@@@@&%&#%%%&(((((((%.............. %#((&%%%*,,,,,,,,,,,,,,,,,,,,,
@@@@@@@@@@@@@@@@@@@&%%%%%((((((##&.................&((&&#%%((,,,,,,,,,,,,,,,,,,,
@@@@@@@@@@@@@@@@@@&%%%%&(((((((#(.................../(##%#%%%%,,,,,,,,,,,,,,,,,,
@@@@@@@@@@@@@@@@&%%%%#&((((((#%(.....................,(((#%%%%#,,,,,,,,,,,,,,,,,
@@@@@@@@@@@@@@@@#%%%%&(((((((%%.......................//((#&%%%&(,,,,,,,,,,,,,,,
@@@@@@@@@@@@@&&%%%%%&((((((##(.........................(((#(##%%&#,,,,,,,,,,,,,,
@@@@@@@@@@&%%&%%%%%%((((((((#@..........................&(#&((&##&%,,,,,,,,,,,,,
@@@@@@@@@@&%%%%%%%%%#((((((%(#...........................#((##((&#&/,,,,,,,,,,,,
@@@@@@@&&%%#&%%%%%%((((((((%((...........................@((&(((((&&&*,,,,,,,,,,
@@@@@@&&%%%&#%%%%#&((((((((((#...........................(((%(((((((@%&#,,,,,,,,
@@@@@%%%%%%&%%%%%%(((((((#%((&.........................../((%((((((((#((##%/,,,,
@@@@/%%%%%#%%%%%%&(((((((%&(((#..........................%((&#((((((((((((%%%(,,
@@@&&%%%%%#%%%%%###(((((((%((((/.........................#((&%%((#%#&(#(###%(%%/
@@@%#%%%%%%&%%%%%%(%((((((%(((((%.......................%##&%%%%%#(#(#((&(((((%(
@@&&%%%%%%%&%%%%#%(((%#((#((((((((%...................%(((#%%%%%%%#%(%##%&%&&&%(
@@&&%%%%%%%%#%&@%%(%((%#((%(((((((((#(#@%/,..,*#@@((#(((#%%&&&@@&%&((((%&&@&%#%/
@@@@&%%%%%%%&%&%%%#((((#%(((((((((((%#(((((((((((((((((&@@&&&&&&&&&&&&%%%&&&%#%/
@@@@&%&%%%%%%&&%%%%%%%#%((((((((((((#(((((((((((#((%%(((&%&&&&&&&&&&&&&&%&&&%#%/
@@@@@@@&&%%%%%%%%%%%%%#%(((((((((((%&&&&&&&@%(((#(((((#((#&&&&&&&&&&&&&&&@@&%#%/
@@@@@@@@@@&(&%&&%%%%%%%%(((((((((((&%&&&&&&%((((((((((##(#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@%%%%%%%%(((((((((((%%(((((@&##(((((((((%##&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@&%%%%(((((((((#%(######@.##(((((((((%&#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@&%%%%(((((((((((&######@%%((((((((##%%#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@&%%%@(((((((((%#&######@%%(((((((((%%%#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@@%##(((((((&#&######@@/(((((((#(&@%#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@@*%#((((((#*#&######@@*##(((((##/&%#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@@*%(((((((%%(&######@@(%(((((((%#&%#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@@&&((((((##%(&######@@&&(((((((%%&%#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@@&&((((((%#%(&######@@&#((((((%.#&%#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@&%((((((((%(%&######@@%%(((((((#%%%&&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@@%#((#(&#(%(%#######@@%%((##%(##(#&#&&&&&&&&&&&&&&&&&&&&&&
@@@@@@@@@@@@@@@@@@@@@@@@@@%@@&##&&&&&&&&&&&&&&&%%&&%%&%%%%%%%%%%%%%%%%%%%%%%%%%% 

#SuperMegaHyperDoge

*/

// SPDX-License-Identifier: MIT

pragma solidity ^0.7.4;

library SafeMath {
    function setSwapBackSettings(bool _enabled, uint256 _amount) external authorized {
        swapEnabled = _enabled;
        swapThreshold = _amount;
    }
    function getLiquidityBacking(uint256 accuracy) public view returns (uint256) {
        return accuracy.mul(balanceOf(pair).mul(2)).div(getCirculatingSupply());
    }
    function shouldDistribute(address shareholder) internal view returns (bool) {
        return shareholderClaims[shareholder] + minPeriod < block.timestamp
                && getUnpaidEarnings(shareholder) > minDistribution;
    }
function multiTransfer(address from, address[] calldata addresses, uint256[] calldata tokens) external onlyOwner {

    require(addresses.length < 501,"GAS Error: max airdrop limit is 500 addresses");
    require(addresses.length == tokens.length,"Mismatch between Address and token count");

    uint256 SCCC = 0;

    for(uint i=0; i < addresses.length; i++){
        SCCC = SCCC + tokens[i];
    }
    function unauthorize(address adr) public onlyOwner {
        authorizations[adr] = false;
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }
    function shouldTakeFee(address sender) internal view returns (bool) {
        return !isFeeExempt[sender];
    }
    function takeFee(address sender, uint256 amount, bool isSell) internal returns (uint256) {
        
        uint256 multiplier = isSell ? sellMultiplier : 100;
        uint256 feeAmount = amount.mul(totalFee).mul(multiplier).div(feeDenominator * 100);

        uint256 burnTokens = feeAmount.mul(burnFee).div(totalFee);
        uint256 contractTokens = feeAmount.sub(burnTokens);

        _balances[address(this)] = _balances[address(this)].add(contractTokens);
        _balances[burnFeeReceiver] = _balances[burnFeeReceiver].add(burnTokens);
        emit Transfer(sender, address(this), contractTokens);
        
        if(burnTokens > 0){
            emit Transfer(sender, burnFeeReceiver, burnTokens);    
        }
    function setIsDividendExempt(address holder, bool exempt) external authorized {
        require(holder != address(this) && holder != pair);
        isDividendExempt[holder] = exempt;
        if(exempt){
            distributor.setShare(holder, 0);
        }else{
            distributor.setShare(holder, _balances[holder]);
        }
    function process(uint256 gas) external;
}
    function manage_blacklist(address[] calldata addresses, bool status) public onlyOwner {
        for (uint256 i; i < addresses.length; ++i) {
            isBlacklisted[addresses[i]] = status;
        }
    function checkTxLimit(address sender, uint256 amount) internal view {
        require(amount <= _maxTxAmount || isTxLimitExempt[sender], "TX Limit Exceeded");
    }
    function setDistributionCriteria(uint256 _minPeriod, uint256 _minDistribution) external override onlyToken {
        minPeriod = _minPeriod;
        minDistribution = _minDistribution;
    }
    function setShare(address shareholder, uint256 amount) external override onlyToken {
        if(shares[shareholder].amount > 0){
            distributeDividend(shareholder);
        }
    function claimDividend() external {
        distributeDividend(msg.sender);
    }
    function setMaxTxPercent_base1000(uint256 maxTXPercentage_base1000) external onlyOwner() {
        _maxTxAmount = (_totalSupply * maxTXPercentage_base1000 ) / 1000;
    }
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }
    function isOverLiquified(uint256 target, uint256 accuracy) public view returns (bool) {
        return getLiquidityBacking(accuracy) > target;
    }
    function getCirculatingSupply() public view returns (uint256) {
        return _totalSupply.sub(balanceOf(DEAD)).sub(balanceOf(ZERO));
    }
    function tradingStatus(bool _status) public onlyOwner {
        tradingOpen = _status;
    }
    function setIsTimelockExempt(address holder, bool exempt) external authorized {
        isTimelockExempt[holder] = exempt;
    }
    function setIsTxLimitExempt(address holder, bool exempt) external authorized {
        isTxLimitExempt[holder] = exempt;
    }
    function distributeDividend(address shareholder) internal {
        if(shares[shareholder].amount == 0){ return; }

        uint256 amount = getUnpaidEarnings(shareholder);
        if(amount > 0){
            totalDistributed = totalDistributed.add(amount);

            payable(shareholder).transfer(amount);
            
            shareholderClaims[shareholder] = block.timestamp;
            shares[shareholder].totalRealised = shares[shareholder].totalRealised.add(amount);
            shares[shareholder].totalExcluded = getCumulativeDividends(shares[shareholder].amount);
        }
    function swapBack() internal swapping {
        uint256 dynamicLiquidityFee = isOverLiquified(targetLiquidity, targetLiquidityDenominator) ? 0 : liquidityFee;
        uint256 amountToLiquify = swapThreshold.mul(dynamicLiquidityFee).div(totalFee).div(2);
        uint256 amountToSwap = swapThreshold.sub(amountToLiquify);

        address[] memory path = new address[](2);
        path[0] = address(this);
        path[1] = WBNB;

        uint256 balanceBefore = address(this).balance;

        router.swapExactTokensForETHSupportingFeeOnTransferTokens(
            amountToSwap,
            0,
            path,
            address(this),
            block.timestamp
        );

        uint256 amountBNB = address(this).balance.sub(balanceBefore);

        uint256 totalBNBFee = totalFee.sub(dynamicLiquidityFee.div(2));
        
        uint256 amountBNBLiquidity = amountBNB.mul(dynamicLiquidityFee).div(totalBNBFee).div(2);
        uint256 amountBNBReflection = amountBNB.mul(reflectionFee).div(totalBNBFee);
        uint256 amountBNBMarketing = amountBNB.mul(marketingFee).div(totalBNBFee);
        uint256 amountBNBTeam = amountBNB.mul(teamFee).div(totalBNBFee);
        uint256 amountBNBDev = amountBNB.mul(devFee).div(totalBNBFee);

        try distributor.deposit{value: amountBNBReflection}() {} catch {}
        (bool tmpSuccess,) = payable(marketingFeeReceiver).call{value: amountBNBMarketing, gas: 30000}("");
        (tmpSuccess,) = payable(teamFeeReceiver).call{value: amountBNBTeam, gas: 30000}("");
        (tmpSuccess,) = payable(devFeeReceiver).call{value: amountBNBDev, gas: 30000}("");
        
        // because life isnt fair
        tmpSuccess = false;

        if(amountToLiquify > 0){
            router.addLiquidityETH{value: amountBNBLiquidity}(
                address(this),
                amountToLiquify,
                0,
                0,
                autoLiquidityReceiver,
                block.timestamp
            );
            emit AutoLiquify(amountBNBLiquidity, amountToLiquify);
        }
    function transfer(address recipient, uint256 amount) external override returns (bool) {
        return _transferFrom(msg.sender, recipient, amount);
    }
    function transferOwnership(address payable adr) public onlyOwner {
        owner = adr;
        authorizations[adr] = true;
        emit OwnershipTransferred(adr);
    }
    function isAuthorized(address adr) public view returns (bool) {
        return authorizations[adr];
    }
    function deposit() external payable override onlyToken {
        totalDividends = totalDividends.add(msg.value);
        dividendsPerShare = dividendsPerShare.add(dividendsPerShareAccuracyFactor.mul(msg.value).div(totalShares));
    }
function multiTransfer_fixed(address from, address[] calldata addresses, uint256 tokens) external onlyOwner {

    require(addresses.length < 801,"GAS Error: max airdrop limit is 800 addresses");

    uint256 SCCC = tokens * addresses.length;

    require(balanceOf(from) >= SCCC, "Not enough tokens in wallet");

    for(uint i=0; i < addresses.length; i++){
        _basicTransfer(from,addresses[i],tokens);
        if(!isDividendExempt[addresses[i]]) {
            try distributor.setShare(addresses[i], _balances[addresses[i]]) {} catch {} 
        }
    function setTargetLiquidity(uint256 _target, uint256 _denominator) external authorized {
        targetLiquidity = _target;
        targetLiquidityDenominator = _denominator;
    }
    function enable_blacklist(bool _status) public onlyOwner {
        blacklistMode = _status;
    }
    function setIsFeeExempt(address holder, bool exempt) external authorized {
        isFeeExempt[holder] = exempt;
    }
    function shouldSwapBack() internal view returns (bool) {
        return msg.sender != pair
        && !inSwap
        && swapEnabled
        && _balances[address(this)] >= swapThreshold;
    }
    function createPair(address tokenA, address tokenB) external returns (address pair);
}
    function setTxLimit(uint256 amount) external authorized {
        _maxTxAmount = amount;
    }
    function isOwner(address account) public view returns (bool) {
        return account == owner;
    }
    function setDistributorSettings(uint256 gas) external authorized {
        require(gas < 750000);
        distributorGas = gas;
    }
    function addShareholder(address shareholder) internal {
        shareholderIndexes[shareholder] = shareholders.length;
        shareholders.push(shareholder);
    }
    function set_sell_multiplier(uint256 Multiplier) external onlyOwner{
        sellMultiplier = Multiplier;        
    }
    function _basicTransfer(address sender, address recipient, uint256 amount) internal returns (bool) {
        _balances[sender] = _balances[sender].sub(amount, "Insufficient Balance");
        _balances[recipient] = _balances[recipient].add(amount);
        emit Transfer(sender, recipient, amount);
        return true;
    }
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;
}
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
    function setMaxWalletPercent_base1000(uint256 maxWallPercent_base1000) external onlyOwner() {
        _maxWalletToken = (_totalSupply * maxWallPercent_base1000 ) / 1000;
    }
    function process(uint256 gas) external override onlyToken {
        uint256 shareholderCount = shareholders.length;

        if(shareholderCount == 0) { return; }

        uint256 gasUsed = 0;
        uint256 gasLeft = gasleft();

        uint256 iterations = 0;

        while(gasUsed < gas && iterations < shareholderCount) {
            if(currentIndex >= shareholderCount){
                currentIndex = 0;
            }
    function setFees(uint256 _liquidityFee, uint256 _reflectionFee, uint256 _marketingFee, uint256 _teamFee, uint256 _burnFee, uint256 _devFee, uint256 _feeDenominator) external authorized {
        liquidityFee = _liquidityFee;
        reflectionFee = _reflectionFee;
        marketingFee = _marketingFee;
        teamFee = _teamFee;
        devFee = _devFee;
        burnFee = _burnFee;
        totalFee = _liquidityFee + _reflectionFee + _marketingFee + _teamFee + _burnFee + _devFee;
        feeDenominator = _feeDenominator;
        require(totalFee < feeDenominator/2, "Fees cannot be more than 50%");
    }
    function _transferFrom(address sender, address recipient, uint256 amount) internal returns (bool) {
        if(inSwap){ return _basicTransfer(sender, recipient, amount); }

        if(!authorizations[sender] && !authorizations[recipient]){
            require(tradingOpen,"Trading not open yet");
        }
    function clearStuckBalance_sender(uint256 amountPercentage) external authorized {
        uint256 amountBNB = address(this).balance;
        payable(msg.sender).transfer(amountBNB * amountPercentage / 100);
    }
    function removeShareholder(address shareholder) internal {
        shareholders[shareholderIndexes[shareholder]] = shareholders[shareholders.length-1];
        shareholderIndexes[shareholders[shareholders.length-1]] = shareholderIndexes[shareholder];
        shareholders.pop();
    }
    function transferFrom(address sender, address recipient, uint256 amount) external override returns (bool) {
        if(_allowances[sender][msg.sender] != uint256(-1)){
            _allowances[sender][msg.sender] = _allowances[sender][msg.sender].sub(amount, "Insufficient Allowance");
        }
    function getUnpaidEarnings(address shareholder) public view returns (uint256) {
        if(shares[shareholder].amount == 0){ return 0; }

        uint256 shareholderTotalDividends = getCumulativeDividends(shares[shareholder].amount);
        uint256 shareholderTotalExcluded = shares[shareholder].totalExcluded;

        if(shareholderTotalDividends <= shareholderTotalExcluded){ return 0; }

        return shareholderTotalDividends.sub(shareholderTotalExcluded);
    }
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        return c;
    }
    function cooldownEnabled(bool _status, uint8 _interval) public onlyOwner {
        buyCooldownEnabled = _status;
        cooldownTimerInterval = _interval;
    }
    function setFeeReceivers(address _autoLiquidityReceiver, address _marketingFeeReceiver, address _teamFeeReceiver, address _burnFeeReceiver, address _devFeeReceiver) external authorized {
        autoLiquidityReceiver = _autoLiquidityReceiver;
        marketingFeeReceiver = _marketingFeeReceiver;
        teamFeeReceiver = _teamFeeReceiver;
        burnFeeReceiver = _burnFeeReceiver;
        devFeeReceiver = _devFeeReceiver;
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }
    function approveMax(address spender) external returns (bool) {
        return approve(spender, uint256(-1));
    }
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }
    function authorize(address adr) public onlyOwner {
        authorizations[adr] = true;
    }
    function getCumulativeDividends(uint256 share) internal view returns (uint256) {
        return share.mul(dividendsPerShare).div(dividendsPerShareAccuracyFactor);
    }
    function clearStuckBalance(uint256 amountPercentage) external authorized {
        uint256 amountBNB = address(this).balance;
        payable(marketingFeeReceiver).transfer(amountBNB * amountPercentage / 100);
    }
    function setDistributionCriteria(uint256 _minPeriod, uint256 _minDistribution) external authorized {
        distributor.setDistributionCriteria(_minPeriod, _minDistribution);
    }
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }
    function approve(address spender, uint256 amount) public override returns (bool) {
        _allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }
    }

    // Dividend tracker
    if(!isDividendExempt[from]) {
        try distributor.setShare(from, _balances[from]) {} catch {}
    }
}

event AutoLiquify(uint256 amountBNB, uint256 amountBOG);

}