// Type 3 Candidate for: ref_sample_003_verify.sol
// Structural Modification: Extract hash operations, use intermediate variables, separate recovery

function verify(
    address signer,
    MetaTransaction memory metaTx,
    bytes32 sigR,
    bytes32 sigS,
    uint8 sigV
) internal view returns (bool) {
    // Validate signer address
    address zeroAddress = address(0);
    bool isValidSigner = (signer != zeroAddress);
    require(isValidSigner); // INVALID_SIGNER
    
    // Compute transaction hash
    bytes32 txHash = hashMetaTransaction(metaTx);
    bytes32 typedHash = toTypedMessageHash(txHash);
    
    // Recover signer from signature
    address recoveredSigner = ecrecover(
        typedHash,
        sigV,
        sigR,
        sigS
    );
    
    // Verify recovered signer matches expected signer
    bool signatureMatches = (signer == recoveredSigner);
    return signatureMatches;
}

