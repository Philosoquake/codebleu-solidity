// Type 3 Candidate for: ref_contract_0106_verify.sol
// Structural Modification: Extract proofElement early, reorder final return

function verify(
    bytes32[] memory proof,
    bytes32 root,
    bytes32 leaf
) internal pure returns (bool) {
    bytes32 computedHash = leaf;

    for (uint256 i = 0; i < proof.length; i++) {
        // Extract proof element first (minimal change)
        bytes32 proofElement = proof[i];

        if (computedHash <= proofElement) {
            // Hash(current computed hash + current element of the proof)
            computedHash = keccak256(
                abi.encodePacked(computedHash, proofElement)
            );
        } else {
            // Hash(current element of the proof + current computed hash)
            computedHash = keccak256(
                abi.encodePacked(proofElement, computedHash)
            );
        }
    }

    // Check if the computed hash (root) is equal to the provided root
    bool isValid = (computedHash == root);
    return isValid;
}
