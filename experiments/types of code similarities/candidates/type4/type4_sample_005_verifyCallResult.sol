// Type 4 Candidate for: ref_sample_005_verifyCallResult.sol
// Functional Similarity: Same verification, inverted logic with renamed variables

function verifyCallResult(
    bool ok,
    bytes memory result,
    string memory err
) internal pure returns (bytes memory) {
    // Handle failure first (inverted)
    if (!ok) {
        // Extract data length
        uint256 len = result.length;
        bool hasData = (len > 0);
        
        if (hasData) {
            // Extract size
            uint256 sz;
            assembly {
                sz := mload(result)
            }
            
            // Revert with data
            assembly {
                revert(add(32, result), sz)
            }
        } else {
            revert(err);
        }
    }
    
    // Success case
    return result;
}

