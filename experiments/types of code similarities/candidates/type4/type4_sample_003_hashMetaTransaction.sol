// Type 4 Candidate for: ref_sample_003_hashMetaTransaction.sol
// Functional Similarity: Same hash computation, step-by-step with renamed variables

function hashMetaTransaction(MetaTransaction memory tx)
    internal
    pure
    returns (bytes32)
{
    // Extract transaction components
    bytes32 typeHash = META_TRANSACTION_TYPEHASH;
    uint256 n = tx.nonce;
    address f = tx.from;
    bytes memory sig = tx.functionSignature;
    
    // Hash function signature
    bytes32 sigHash = keccak256(sig);
    
    // Encode all data
    bytes memory data = abi.encode(typeHash, n, f, sigHash);
    
    // Compute final hash
    bytes32 h = keccak256(data);
    return h;
}

