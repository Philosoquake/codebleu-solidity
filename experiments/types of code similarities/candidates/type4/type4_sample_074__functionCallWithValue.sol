// Type 4 Candidate for: ref_sample_074__functionCallWithValue.sol
// Functional Similarity: Same call logic, inverted checks with renamed variables

function _functionCallWithValue(address tgt, bytes memory d, uint256 val, string memory err) private returns (bytes memory) {
    // Validate target is contract
    bool isCtrt = isContract(tgt);
    require(isCtrt, "Address: call to non-contract");

    // Execute low-level call
    (bool ok, bytes memory result) = tgt.call{ value: val }(d);
    
    // Handle result
    if (!ok) {
        // Check for revert data
        uint256 len = result.length;
        bool hasData = (len > 0);
        
        if (hasData) {
            // Extract and bubble revert
            uint256 sz;
            assembly {
                sz := mload(result)
            }
            
            assembly {
                revert(add(32, result), sz)
            }
        } else {
            revert(err);
        }
    }
    
    return result;
}

