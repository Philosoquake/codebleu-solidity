// Type 4 Candidate for: ref_sample_074_transfer.sol
// Functional Similarity: Same transfer call, step-by-step encoding with renamed variables

function transfer(
    address asset,
    address to,
    uint256 amt
) internal returns (bool) {
    // Build transfer signature
    bytes memory callSig = abi.encodeWithSignature(
        "transfer(address,uint256)",
        to,
        amt
    );
    
    // Execute wrapped call
    bool ok = wrapCall(asset, callSig);
    return ok;
}

