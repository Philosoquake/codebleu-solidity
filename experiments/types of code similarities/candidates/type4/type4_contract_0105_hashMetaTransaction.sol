// Type 4 Candidate for: ref_contract_0105_hashMetaTransaction.sol
// Functional Similarity: Same hash computation, step-by-step with different variable names

function hashMetaTransaction(MetaTransaction memory metaTx)
    internal
    pure
    returns (bytes32)
{
    // Extract transaction data step-by-step
    bytes32 typeHash = META_TRANSACTION_TYPEHASH;
    uint256 txNonce = metaTx.nonce;
    address txFrom = metaTx.from;
    bytes memory funcSig = metaTx.functionSignature;
    
    // Hash function signature
    bytes32 funcHash = keccak256(funcSig);
    
    // Encode all parameters
    bytes memory encoded = abi.encode(
        typeHash,
        txNonce,
        txFrom,
        funcHash
    );
    
    // Compute final hash
    bytes32 result = keccak256(encoded);
    return result;
}

