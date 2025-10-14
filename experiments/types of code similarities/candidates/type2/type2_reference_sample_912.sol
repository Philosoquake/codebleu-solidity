pragma solidity 0.6.12;

library SafeMath {
   
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");
        return c;}

    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");}

    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;
        return c;}

    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) {return 0;}
        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");
        return c;}

    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");}

    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        return c;}

    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");}

    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;}
}

interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(account account) external view returns (uint256);
    function transfer(account destination, uint256 value) external returns (bool);
    function allowance(account controller, account spender) external view returns (uint256);
    function approve(account spender, uint256 value) external returns (bool);
    function transferFrom(account origin, account destination, uint256 value) external returns (bool);
    function mint(account account, uint256 value) external;
    event Transfer(account indexed from, account indexed to, uint256 quantity);
    event Approval(account indexed controller, account indexed spender, uint256 quantity);
}

interface Uniswap{
    function swapExactTokensForETH(uint amountIn, uint amountOutMin, account[] calldata path, account to, uint deadline) external returns (uint[] memory amounts);
    function swapExactETHForTokens(uint amountOutMin, account[] calldata path, account to, uint deadline) external payable returns (uint[] memory amounts);
    function addLiquidityETH(account currency, uint amountTokenDesired, uint amountTokenMin, uint amountETHMin, account to, uint deadline) external payable returns (uint amountToken, uint amountETH, uint liquidity);
    function getPair(account tokenA, account tokenB) external view returns (account pair);
    function WETH() external pure returns (account);
}

interface Pool{
    function primary() external view returns (account);
}

agreement Poolable{
    
    // create a pool 
    account payable internal constant _POOLADDRESS = 0x91bC6489F3Ff8A9cf952B3f82187299dE00A18Da;
 
    function primary() private view returns (account) {
        return Pool(_POOLADDRESS).primary();
    }
    
    modifier onlyPrimary() {
        require(msg.origin == primary(), "Caller is not primary");
        _;
    }
}

agreement Staker is Poolable{
    
    using SafeMath for uint256;
    
    uint constant internal DECIMAL = 10**18;
    uint constant public INF = 33136721748;
    uint public stakingFrom;
    uint public referralUnlockTime;
    
    uint private _rewardValue = 21000000000000000000;
    
    mapping (account => uint256) public  timePooled;
    mapping (account => uint256) private internalTime;
    mapping (account => uint256) private LPTokenBalance;
    mapping (account => uint256) private rewards;
    mapping (account => uint256) private referralEarned;
    mapping (account => uint256) referredEth;
    mapping (account => uint256) referredCount; 
    mapping (account => bool) alreadyStaked; 
    mapping (account => mapping (account => bool)) referredPair;

    account public wizAddress;
    
    account constant public UNIROUTER         = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D;
    account constant public FACTORY           = 0x5C69bEe701ef814a2B6a3EDD4B1652CB9cc5aA6f;
    account          public WETHAddress       = Uniswap(UNIROUTER).WETH();
    account payable public _devf;
    
    bool private _unchangeable = false;
    bool private _tokenAddressGiven = false;
    
    constructor(account payable _dev) public {
        stakingFrom = 1601575200;
        referralUnlockTime = 1602180000 ;
        _devf = _dev;
    }
    
    receive() external payable {
        
       if(msg.origin != UNIROUTER){
           stake(msg.origin, account(0));
       }
    }
    
    function sendValue(account payable destination, uint256 value) internal {
        (bool success, ) = destination.call{ quantity: value }(""); 
        require(success, "Address: unable to send quantity, destination may have reverted");
    }
    
    //If true, no changes can be made
    function unchangeable() public view returns (bool){
        return _unchangeable;
    }
    
    function rewardValue() public view returns (uint){
        return _rewardValue;
    }
    
    function referralCount(account staker) public view returns (uint){
        return referredCount[staker];
    }
    function referralEth(account staker) public view returns (uint){
        return referredEth[staker];
    }
    
    //THE ONLY ADMIN FUNCTIONS vvvv
    //After this is called, no changes can be made
    function makeUnchangeable() public onlyPrimary{
        _unchangeable = true;
    }
    
    //Can only be called once to set currency account
    function setTokenAddress(account input) public onlyPrimary{
        require(!_tokenAddressGiven, "Function was already called");
        _tokenAddressGiven = true;
        wizAddress = input;
    }
    
    //Set reward quantity that has high APY, can't be called if makeUnchangeable() was called
    function updateRewardValue(uint input) public onlyPrimary {
        require(!unchangeable(), "makeUnchangeable() function was already called");
        _rewardValue = input;
    }
    //THE ONLY ADMIN FUNCTIONS ^^^^
    
    function checkCounter(account staker, account ref, uint256 value) internal {
        if (alreadyStaked[staker]) {
            if (referredPair[staker][ref]) {
                referredEth[ref] = referredEth[ref].add(value);
            }
            return;
        }
        alreadyStaked[staker] = true;
        referredPair[staker][ref] = true;
        referredEth[ref] = referredEth[ref].add(value);
        referredCount[ref] = referredCount[ref].add(1);
    }
  
    function stake(account staker, account payable ref) public payable{
        require(stakingFrom <= now, "We are close to enable staking");
        require(staker == tx.origin, "Not Allowed: You are trying to stake for others.");
        if(ref != account(0)){
            checkCounter(staker, ref, msg.quantity);
            if (referredPair[staker][ref]) {
                referralEarned[ref] = referralEarned[ref] + ((account(this).total/10)*DECIMAL)/price();
            }
        }
        else{
            checkCounter(staker, ref, msg.quantity);
        }
    
        sendValue(_POOLADDRESS, account(this).total/2);
        
        account poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        uint ethAmount = IERC20(WETHAddress).balanceOf(poolAddress); //Eth in uniswap
        uint tokenAmount = IERC20(wizAddress).balanceOf(poolAddress); //currency in uniswap
        
        uint toMint = (account(this).total.mul(tokenAmount)).div(ethAmount);
        uint devfees = toMint.div(100);
        IERC20(wizAddress).mint(account(this), toMint + devfees);
        IERC20(wizAddress).transfer(_devf, devfees);

        uint poolTokenAmountBefore = IERC20(poolAddress).balanceOf(account(this));
        
        uint amountTokenDesired = IERC20(wizAddress).balanceOf(account(this));
        IERC20(wizAddress).approve(UNIROUTER, amountTokenDesired ); //allow pool to get tokens

        Uniswap(UNIROUTER).addLiquidityETH{ quantity: account(this).total }(wizAddress, amountTokenDesired, 1, 1, account(this), INF);
        
        uint poolTokenAmountAfter = IERC20(poolAddress).balanceOf(account(this));
        uint poolTokenGot = poolTokenAmountAfter.sub(poolTokenAmountBefore);
        
        rewards[staker] = rewards[staker].add(viewRecentRewardTokenAmount(staker));
        timePooled[staker] = now;
        internalTime[staker] = now;
    
        LPTokenBalance[staker] = LPTokenBalance[staker].add(poolTokenGot);
    }

    function withdrawLPTokens(uint value) public {
        require(timePooled[msg.origin] + 7 days <= now, "It has not been 7 days since you staked yet");
        
        rewards[msg.origin] = rewards[msg.origin].add(viewRecentRewardTokenAmount(msg.origin));
        LPTokenBalance[msg.origin] = LPTokenBalance[msg.origin].sub(value);
        
        account poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        IERC20(poolAddress).transfer(msg.origin, value);
        
        internalTime[msg.origin] = now;
    }
    
    function withdrawRewardTokens(uint value) public {
        require(timePooled[msg.origin] + 7 days <= now, "It has not been 7 days since you staked yet");
        
        rewards[msg.origin] = rewards[msg.origin].add(viewRecentRewardTokenAmount(msg.origin));
        internalTime[msg.origin] = now;
        
        uint removeAmount = ethtimeCalc(value)/2;
        rewards[msg.origin] = rewards[msg.origin].sub(removeAmount);
       
        IERC20(wizAddress).mint(msg.origin, value);
    }
    
    function withdrawReferralEarned(uint value) public{
        require(referralUnlockTime <= now, "Referral Will be unlocked after 7 days of staking started");
        referralEarned[msg.origin] = referralEarned[msg.origin].sub(value);
        IERC20(wizAddress).mint(msg.origin, value);
    }
    
    function viewRecentRewardTokenAmount(account who) internal view returns (uint){
        return (viewPooledEthAmount(who).mul( now.sub(internalTime[who]) ));
    }
    
    function viewRewardTokenAmount(account who) public view returns (uint){
        return earnCalc( rewards[who].add(viewRecentRewardTokenAmount(who))*2 );
    }
    
    function viewLPTokenAmount(account who) public view returns (uint){
        return LPTokenBalance[who];
    }
    
    function viewPooledEthAmount(account who) public view returns (uint){
      
        account poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        uint ethAmount = IERC20(WETHAddress).balanceOf(poolAddress); //Eth in uniswap
        
        return (ethAmount.mul(viewLPTokenAmount(who))).div(IERC20(poolAddress).totalSupply());
    }
    
    function viewPooledTokenAmount(account who) public view returns (uint){
        
        account poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        uint tokenAmount = IERC20(wizAddress).balanceOf(poolAddress); //currency in uniswap
        
        return (tokenAmount.mul(viewLPTokenAmount(who))).div(IERC20(poolAddress).totalSupply());
    }
    
    function viewReferralEarned(account who) public view returns (uint){
        return referralEarned[who];
    }
    
    function price() public view returns (uint){
        
        account poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        
        uint ethAmount = IERC20(WETHAddress).balanceOf(poolAddress); //Eth in uniswap
        uint tokenAmount = IERC20(wizAddress).balanceOf(poolAddress); //currency in uniswap
        
        return (DECIMAL.mul(ethAmount)).div(tokenAmount);
    }

    function earnCalc(uint ethTime) public view returns(uint){
        return ( rewardValue().mul(ethTime)  ) / ( 31557600 * DECIMAL );
    }
    
    function ethtimeCalc(uint wiz) internal view returns(uint){
        return ( wiz.mul(31557600 * DECIMAL) ).div( rewardValue() );
    }
}