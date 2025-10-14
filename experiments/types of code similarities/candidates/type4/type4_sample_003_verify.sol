// Type 4 Candidate for: ref_sample_003_verify.sol
// Functional Similarity: Same verification, extracted hash operations with renamed variables

function verify(
    address sig,
    MetaTransaction memory tx,
    bytes32 r,
    bytes32 s,
    uint8 v
) internal view returns (bool) {
    // Check signer validity
    address zero = address(0);
    bool nonZero = (sig != zero);
    require(nonZero); // INVALID_SIGNER
    
    // Compute transaction hash
    bytes32 txHash = hashMetaTransaction(tx);
    bytes32 typed = toTypedMessageHash(txHash);
    
    // Recover signer
    address rec = ecrecover(typed, v, r, s);
    
    // Verify match
    bool match = (sig == rec);
    return match;
}

