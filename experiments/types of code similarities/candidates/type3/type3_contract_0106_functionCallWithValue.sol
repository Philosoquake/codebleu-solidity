// Type 3 Candidate for: ref_contract_0106_functionCallWithValue.sol
// Structural Modification: Reorder require statements, extract call in separate line

function functionCallWithValue(
    address target,
    bytes memory data,
    uint256 value,
    string memory errorMessage
) internal returns (bytes memory) {
    // Reorder: check target first
    require(isContract(target), "Address: call to non-contract");
    
    require(
        address(this).balance >= value,
        "Address: insufficient balance for call"
    );

    // Extract call execution
    (bool success, bytes memory returndata) = target.call{value: value}(data);
    
    return _verifyCallResult(success, returndata, errorMessage);
}
