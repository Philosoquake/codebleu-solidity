// Type 4 Candidate for: ref_sample_074_transferFrom.sol
// Functional Similarity: Same transferFrom, extracted signature with renamed variables

function transferFrom(
    address asset,
    address from,
    address to,
    uint256 amt
) internal returns (bool) {
    // Encode call data
    bytes memory data = abi.encodeWithSignature(
        "transferFrom(address,address,uint256)",
        from,
        to,
        amt
    );
    
    // Wrap and execute
    bool result = wrapCall(asset, data);
    return result;
}

