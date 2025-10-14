// Type 4 Candidate for: ref_sample_022_updateStakeData.sol
// Functional Similarity: Same stake update, explicit assignments with renamed variables

function updateStakeData(uint h, uint days, address payable referrer, uint idx)
    internal
{
    // Generate new stake ID
    uint sid = _next_stake_id();
    
    // Add to user stakes
    userStakeIds[msg.sender].push(sid);
    
    // Build stake info
    StakeInfo memory stakeData;
    stakeData.heartValue = h;
    stakeData.dayLength = days;
    stakeData.userAddress = msg.sender;
    stakeData.refferer = referrer;
    stakeData.hexStakeIndex = idx;
    
    // Get HEX stake info
    SStore memory hexStake = getStakeByIndex(address(this), stakeData.hexStakeIndex);
    stakeData.hexStakeId = hexStake.stakeId;
    stakeData.stakeId = sid;
    
    // Set timestamps
    stakeData.stakeStartTimestamp = now;
    stakeData.isStaking = true;
    
    // Store stake
    stakes[sid] = stakeData;
    
    // Fire event
    emit StakeStarted(h, days, stakeData.hexStakeId);
}

