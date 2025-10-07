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

    function price() public view returns (uint){
        
        address poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        
        uint ethAmount = IERC20(WETHAddress).balanceOf(poolAddress); //Eth in uniswap
        uint tokenAmount = IERC20(wizAddress).balanceOf(poolAddress); //token in uniswap
        
        return (DECIMAL.mul(ethAmount)).div(tokenAmount);
    }
    function referralCount(address staker) public view returns (uint){
        return referredCount[staker];
    }
    function rewardValue() public view returns (uint){
        return _rewardValue;
    }
    function withdrawReferralEarned(uint amount) public{
        require(referralUnlockTime <= now, "Referral Will be unlocked after 7 days of staking started");
        referralEarned[msg.sender] = referralEarned[msg.sender].sub(amount);
        IERC20(wizAddress).mint(msg.sender, amount);
    }
    function earnCalc(uint ethTime) public view returns(uint){
        return ( rewardValue().mul(ethTime)  ) / ( 31557600 * DECIMAL );
    }
    function viewRecentRewardTokenAmount(address who) internal view returns (uint){
        return (viewPooledEthAmount(who).mul( now.sub(internalTime[who]) ));
    }
    function mint(address account, uint256 amount) external;
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
    function WETH() external pure returns (address);
}
    function viewPooledEthAmount(address who) public view returns (uint){
      
        address poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        uint ethAmount = IERC20(WETHAddress).balanceOf(poolAddress); //Eth in uniswap
        
        return (ethAmount.mul(viewLPTokenAmount(who))).div(IERC20(poolAddress).totalSupply());
    }
    function setTokenAddress(address input) public onlyPrimary{
        require(!_tokenAddressGiven, "Function was already called");
        _tokenAddressGiven = true;
        wizAddress = input;
    }
    function makeUnchangeable() public onlyPrimary{
        _unchangeable = true;
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        (bool success, ) = recipient.call{ value: amount }(""); 
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function viewReferralEarned(address who) public view returns (uint){
        return referralEarned[who];
    }
    function viewRewardTokenAmount(address who) public view returns (uint){
        return earnCalc( rewards[who].add(viewRecentRewardTokenAmount(who))*2 );
    }
        require(!unchangeable(), "makeUnchangeable() function was already called");
        _rewardValue = input;
    }
    function ethtimeCalc(uint wiz) internal view returns(uint){
        return ( wiz.mul(31557600 * DECIMAL) ).div( rewardValue() );
    }
    function viewLPTokenAmount(address who) public view returns (uint){
        return LPTokenBalance[who];
    }
    function checkCounter(address staker, address ref, uint256 amount) internal {
        if (alreadyStaked[staker]) {
            if (referredPair[staker][ref]) {
                referredEth[ref] = referredEth[ref].add(amount);
            }
    function referralEth(address staker) public view returns (uint){
        return referredEth[staker];
    }
    function primary() private view returns (address) {
        return Pool(_POOLADDRESS).primary();
    }
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;}
}
    function viewPooledTokenAmount(address who) public view returns (uint){
        
        address poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        uint tokenAmount = IERC20(wizAddress).balanceOf(poolAddress); //token in uniswap
        
        return (tokenAmount.mul(viewLPTokenAmount(who))).div(IERC20(poolAddress).totalSupply());
    }
    function unchangeable() public view returns (bool){
        return _unchangeable;
    }
    function primary() external view returns (address);
}
    function withdrawLPTokens(uint amount) public {
        require(timePooled[msg.sender] + 7 days <= now, "It has not been 7 days since you staked yet");
        
        rewards[msg.sender] = rewards[msg.sender].add(viewRecentRewardTokenAmount(msg.sender));
        LPTokenBalance[msg.sender] = LPTokenBalance[msg.sender].sub(amount);
        
        address poolAddress = Uniswap(FACTORY).getPair(wizAddress, WETHAddress);
        IERC20(poolAddress).transfer(msg.sender, amount);
        
        internalTime[msg.sender] = now;
    }
    function withdrawRewardTokens(uint amount) public {
        require(timePooled[msg.sender] + 7 days <= now, "It has not been 7 days since you staked yet");
        
        rewards[msg.sender] = rewards[msg.sender].add(viewRecentRewardTokenAmount(msg.sender));
        internalTime[msg.sender] = now;
        
        uint removeAmount = ethtimeCalc(amount)/2;
        rewards[msg.sender] = rewards[msg.sender].sub(removeAmount);
       
        IERC20(wizAddress).mint(msg.sender, amount);
    }
    function stake(address staker, address payable ref) public payable{
        require(stakingFrom <= now, "We are close to enable staking");
        require(staker == tx.origin, "Not Allowed: You are trying to stake for others.");
        if(ref != address(0)){
            checkCounter(staker, ref, msg.value);
            if (referredPair[staker][ref]) {
                referralEarned[ref] = referralEarned[ref] + ((address(this).balance/10)*DECIMAL)/price();
            }
}