// Type 3 Candidate for: ref_sample_005_verifyCallResult.sol
// Structural Modification: Separate success/failure paths, extract assembly, add variable extraction

function verifyCallResult(
    bool success,
    bytes memory returndata,
    string memory errorMessage
) internal pure returns (bytes memory) {
    // Success path
    if (success) {
        bytes memory data = returndata;
        return data;
    }
    
    // Failure path - check for revert data
    uint256 revertLength = returndata.length;
    bool hasRevertData = (revertLength > 0);
    
    if (hasRevertData) {
        // Extract revert data
        bytes memory revertInfo = returndata;
        
        // Get data size
        uint256 dataSize;
        assembly {
            dataSize := mload(revertInfo)
        }
        
        // Calculate revert pointer
        uint256 pointer;
        assembly {
            pointer := add(32, revertInfo)
        }
        
        // Bubble up revert
        assembly {
            revert(pointer, dataSize)
        }
    } else {
        revert(errorMessage);
    }
}

