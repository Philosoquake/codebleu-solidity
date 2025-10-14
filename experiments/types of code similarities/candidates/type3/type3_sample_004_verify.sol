// Type 3 Candidate for: ref_sample_004_verify.sol
// Structural Modification: Convert to while loop, extract hash computation, add index tracking

function verify(
    bytes32[] memory proof,
    bytes32 root,
    bytes32 leaf
) internal pure returns (bool) {
    bytes32 currentHash = leaf;
    uint256 proofLength = proof.length;
    
    // Use while loop instead of for
    uint256 index = 0;
    while (index < proofLength) {
        bytes32 element = proof[index];
        
        // Determine hash order
        bool hashFirst = (currentHash <= element);
        bytes32 nextHash;
        
        if (hashFirst) {
            // Current hash comes first
            bytes memory data1 = abi.encodePacked(currentHash, element);
            nextHash = keccak256(data1);
        } else {
            // Proof element comes first
            bytes memory data2 = abi.encodePacked(element, currentHash);
            nextHash = keccak256(data2);
        }
        
        currentHash = nextHash;
        index = index + 1;
    }

    // Final verification
    bool rootMatches = (currentHash == root);
    return rootMatches;
}

