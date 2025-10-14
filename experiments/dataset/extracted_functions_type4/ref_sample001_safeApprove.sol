// Extracted from: basic_contracts/sample_001.sol
// Contract: TransferHelper (library)
// Function: safeApprove
// Lines: 120-131

function safeApprove(
    address token,
    address to,
    uint256 value
) internal {
    // bytes4(keccak256(bytes('approve(address,uint256)')));
    (bool success, bytes memory data) = token.call(abi.encodeWithSelector(0x095ea7b3, to, value));
    require(
        success && (data.length == 0 || abi.decode(data, (bool))),
        'TransferHelper::safeApprove: approve failed'
    );
}

