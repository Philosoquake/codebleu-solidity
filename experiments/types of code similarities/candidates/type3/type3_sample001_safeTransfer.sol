// Type 3 Candidate for: ref_sample001_safeTransfer.sol
// Structural Modifications: Extract selector to variable, reorder some logic

function safeTransfer(
    address token,
    address to,
    uint256 value
) internal {
    bytes4 selector = 0xa9059cbb;
    (bool success, bytes memory data) = token.call(abi.encodeWithSelector(selector, to, value));
    require(
        success && (data.length == 0 || abi.decode(data, (bool))),
        'TransferHelper::safeTransfer: transfer failed'
    );
}

