// Type 4 Candidate for: ref_sample_022_getStakeInfo.sol
// Functional Similarity: Same data retrieval, explicit extractions with renamed variables

function getStakeInfo(uint sid)
    public
    view
    returns(
    uint     hVal,
    uint     dLen,
    uint     hexSid,
    uint     hexIdx,
    address payable usr,
    address payable ref,
    uint    ts
    )
{
    // Extract stake data
    StakeInfo storage s = stakes[sid];
    
    // Return individual fields
    hVal = s.heartValue;
    dLen = s.dayLength;
    hexSid = s.hexStakeId;
    hexIdx = s.hexStakeIndex;
    usr = s.userAddress;
    ref = s.refferer;
    ts = s.stakeStartTimestamp;
    
    return(hVal, dLen, hexSid, hexIdx, usr, ref, ts);
}

