// Type 3 Candidate for: ref_sample_004_functionCallWithValue.sol
// Structural Modification: Extract validations, add intermediate variables, change call structure

function functionCallWithValue(
    address target,
    bytes memory data,
    uint256 value,
    string memory errorMessage
) internal returns (bytes memory) {
    // Extract current balance
    uint256 contractBalance = address(this).balance;
    bool hasSufficientFunds = (contractBalance >= value);
    require(hasSufficientFunds, "Address: insufficient balance for call");
    
    // Validate target is contract
    bool targetIsContract = isContract(target);
    require(targetIsContract, "Address: call to non-contract");

    // Prepare call parameters
    bytes memory callData = data;
    uint256 callValue = value;
    
    // Execute low-level call
    (bool callSuccess, bytes memory callReturndata) = target.call{value: callValue}(callData);
    
    // Verify and return result
    bytes memory verifiedResult = _verifyCallResult(callSuccess, callReturndata, errorMessage);
    return verifiedResult;
}

