// Type 4 Candidate for: ref_sample001_safeTransferFrom.sol
// Functional Similarity: Same transfer functionality, different error checking pattern

function safeTransferFrom(
    address token,
    address from,
    address to,
    uint256 value
) internal {
    bytes4 selector = bytes4(keccak256("transferFrom(address,address,uint256)"));
    (bool callOk, bytes memory result) = token.call(abi.encodeWithSelector(selector, from, to, value));
    
    require(callOk, 'TransferHelper::transferFrom: transferFrom failed');
    
    if (result.length != 0) {
        bool transferOk = abi.decode(result, (bool));
        require(transferOk, 'TransferHelper::transferFrom: transferFrom failed');
    }
}

