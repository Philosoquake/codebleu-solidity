// Type 3 Candidate for: ref_sample_004__verifyCallResult.sol
// Structural Modification: Extract data checks, use explicit error handling, change assembly approach

function _verifyCallResult(
    bool success,
    bytes memory returndata,
    string memory errorMessage
) private pure returns (bytes memory) {
    // Handle successful call
    if (success) {
        bytes memory result = returndata;
        return result;
    }
    
    // Handle failed call - extract revert data
    bytes memory revertData = returndata;
    uint256 dataLength = revertData.length;
    bool hasCustomRevert = (dataLength > 0);
    
    if (hasCustomRevert) {
        // Extract revert message size
        uint256 messageSize;
        assembly {
            messageSize := mload(revertData)
        }
        
        // Calculate data pointer
        uint256 dataStart;
        assembly {
            dataStart := add(32, revertData)
        }
        
        // Revert with custom message
        assembly {
            revert(dataStart, messageSize)
        }
    } else {
        // Revert with provided error message
        revert(errorMessage);
    }
}

