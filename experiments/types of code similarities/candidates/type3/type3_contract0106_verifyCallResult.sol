// Type 3 Candidate for: ref_contract_0106__verifyCallResult.sol
// Structural Modification: Invert checks, extract assembly to variable, add explicit data handling

function _verifyCallResult(
    bool success,
    bytes memory returndata,
    string memory errorMessage
) private pure returns (bytes memory) {
    // Handle failure first (inverted logic)
    if (!success) {
        // Extract data length check
        uint256 dataLength = returndata.length;
        bool hasRevertReason = (dataLength > 0);
        
        if (hasRevertReason) {
            // Extract revert reason using assembly
            bytes memory revertReason = returndata;
            uint256 reasonSize;
            
            assembly {
                reasonSize := mload(revertReason)
            }
            
            assembly {
                revert(add(32, revertReason), reasonSize)
            }
        } else {
            revert(errorMessage);
        }
    }
    
    // Success case (reordered to end)
    return returndata;
}

