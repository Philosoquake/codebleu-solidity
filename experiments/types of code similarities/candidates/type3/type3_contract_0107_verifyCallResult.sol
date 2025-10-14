// Type 3 Candidate for: ref_contract_0107_verifyCallResult.sol
// Structural Modification: Extract size in assembly

function verifyCallResult(
    bool success,
    bytes memory returndata,
    string memory errorMessage
) internal pure returns (bytes memory) {
    if (success) {
        return returndata;
    } else {
        // Look for revert reason and bubble it up if present
        if (returndata.length > 0) {
            // Extract size variable
            uint256 returndata_size;
            assembly {
                returndata_size := mload(returndata)
            }
            
            // The easiest way to bubble the revert reason is using memory via assembly
            assembly {
                revert(add(32, returndata), returndata_size)
            }
        } else {
            revert(errorMessage);
        }
    }
}
