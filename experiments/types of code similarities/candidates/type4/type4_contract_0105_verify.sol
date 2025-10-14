// Type 4 Candidate for: ref_contract_0105_verify.sol
// Functional Similarity: Same signature verification, step-by-step recovery with different names

function verify(
    address signer,
    MetaTransaction memory metaTx,
    bytes32 sigR,
    bytes32 sigS,
    uint8 sigV
) internal view returns (bool) {
    // Validate signer not zero
    address zeroAddr = address(0);
    bool validSigner = (signer != zeroAddr);
    require(validSigner); // INVALID_SIGNER
    
    // Compute transaction hash step-by-step
    bytes32 txHash = hashMetaTransaction(metaTx);
    bytes32 typedHash = toTypedMessageHash(txHash);
    
    // Recover address from signature components
    address recovered = ecrecover(
        typedHash,
        sigV,
        sigR,
        sigS
    );
    
    // Compare recovered with expected
    bool matches = (signer == recovered);
    return matches;
}

