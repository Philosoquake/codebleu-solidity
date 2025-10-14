// Type 3 Candidate for: ref_contract_0107_verifyCallResult.sol
// Structural Modification: Extract error extraction logic, use explicit variables, change assembly handling

function verifyCallResult(
    bool success,
    bytes memory returndata,
    string memory errorMessage
) internal pure returns (bytes memory) {
    // Handle success case first (reordered)
    if (success) {
        bytes memory result = returndata;
        return result;
    }
    
    // Handle error case with extracted logic
    uint256 revertDataLength = returndata.length;
    bool hasCustomRevertReason = (revertDataLength > 0);
    
    if (hasCustomRevertReason) {
        // Extract and bubble up revert reason
        bytes memory revertData = returndata;
        uint256 dataSize;
        
        assembly {
            dataSize := mload(revertData)
        }
        
        uint256 dataPointer;
        assembly {
            dataPointer := add(32, revertData)
        }
        
        assembly {
            revert(dataPointer, dataSize)
        }
    }
    
    // Use provided error message
    revert(errorMessage);
}

