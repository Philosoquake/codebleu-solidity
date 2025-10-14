// Type 4 Candidate for: ref_sample_074_approve.sol
// Functional Similarity: Same approval call, extracted encoding with renamed variables

function approve(
    address asset,
    address spndr,
    uint256 amt
) internal returns (bool) {
    // Build function signature
    bytes memory sig = abi.encodeWithSignature(
        "approve(address,uint256)",
        spndr,
        amt
    );
    
    // Execute wrapped call
    bool result = wrapCall(asset, sig);
    return result;
}

