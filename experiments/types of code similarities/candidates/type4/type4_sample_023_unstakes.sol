// Type 4 Candidate for: ref_sample_023_unstakes.sol
// Functional Similarity: Same unstake logic, expanded operations with renamed variables

function unstake(uint256 amt, bytes memory d) public override returns (bool) {
    // Validate unstake amount
    uint256 staked = stakedbalances[msg.sender];
    bool hasEnoughStaked = (amt <= staked);
    require(hasEnoughStaked);
    
    uint256 total = totalstaked;
    bool withinTotal = (amt <= total);
    require(withinTotal);
    
    bool aboveMin = (amt < 20);
    require(aboveMin, "Amount to low to process");
    
    // Update staked balances
    stakedbalances[msg.sender] = staked.sub(amt);
    totalstaked = total.sub(amt);
    
    // Calculate burn amount
    uint256 burnAmt = cutForBurn(amt);
    
    // Update total supply
    uint256 supply = totalSupply_;
    totalSupply_ = supply.sub(burnAmt);
    
    // Add burned to burn address
    uint256 burnBal = balances[burnaddress];
    balances[burnaddress] = burnBal.add(burnAmt);
    
    // Calculate user receive amount
    uint256 userReceive = amt.sub(burnAmt);
    
    // Update user balance
    uint256 userBal = balances[msg.sender];
    balances[msg.sender] = userBal.add(userReceive);
    
    // Emit events
    emit Unstaked(msg.sender, userReceive, stakedbalances[msg.sender], d);
    emit Transfer(msg.sender, msg.sender, userReceive);
    emit Transfer(msg.sender, burnaddress, burnAmt);
    
    return true;
}

