// Type 3 Candidate for: ref_contract_0106_verify.sol
// Structural Modification: Convert to while loop, extract hash operations, add intermediate variables

function verify(
    bytes32[] memory proof,
    bytes32 root,
    bytes32 leaf
) internal pure returns (bool) {
    bytes32 computedHash = leaf;
    uint256 proofLength = proof.length;
    
    // Convert to while loop
    uint256 index = 0;
    while (index < proofLength) {
        bytes32 proofElement = proof[index];
        
        // Extract comparison
        bool isLessThanOrEqual = (computedHash <= proofElement);
        
        // Compute new hash based on ordering
        bytes32 newHash;
        if (isLessThanOrEqual) {
            // Hash(current computed hash + current element of the proof)
            bytes memory hashData = abi.encodePacked(computedHash, proofElement);
            newHash = keccak256(hashData);
        } else {
            // Hash(current element of the proof + current computed hash)
            bytes memory hashData = abi.encodePacked(proofElement, computedHash);
            newHash = keccak256(hashData);
        }
        
        computedHash = newHash;
        index = index + 1;
    }

    // Verify final hash matches root
    bool isValid = (computedHash == root);
    return isValid;
}

