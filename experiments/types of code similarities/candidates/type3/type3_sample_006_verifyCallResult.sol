// Type 3 Candidate for: ref_sample_006_verifyCallResult.sol
// Structural Modification: Invert flow, extract size operations, use intermediate assembly variables

function verifyCallResult(
    bool success,
    bytes memory returndata,
    string memory errorMessage
) internal pure returns (bytes memory) {
    // Handle failure first (inverted)
    if (!success) {
        bytes memory errorData = returndata;
        uint256 errorDataLength = errorData.length;
        bool hasErrorData = (errorDataLength > 0);
        
        if (hasErrorData) {
            // Extract error information using assembly
            bytes memory revertReason = errorData;
            
            uint256 reasonSize;
            assembly {
                reasonSize := mload(revertReason)
            }
            
            uint256 dataPointer;
            assembly {
                dataPointer := add(32, revertReason)
            }
            
            assembly {
                revert(dataPointer, reasonSize)
            }
        } else {
            revert(errorMessage);
        }
    }
    
    // Success case at end (reordered)
    bytes memory successData = returndata;
    return successData;
}

