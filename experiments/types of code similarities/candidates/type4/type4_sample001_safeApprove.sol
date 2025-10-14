// Type 4 Candidate for: ref_sample001_safeApprove.sol
// Functional Similarity: Same approval functionality, completely different validation approach

function safeApprove(
    address token,
    address to,
    uint256 value
) internal {
    bytes memory payload = abi.encodeWithSelector(0x095ea7b3, to, value);
    (bool callSuccess, bytes memory returnData) = token.call(payload);
    
    if (!callSuccess) {
        revert('TransferHelper::safeApprove: approve failed');
    }
    
    if (returnData.length > 0) {
        bool approvalResult = abi.decode(returnData, (bool));
        if (!approvalResult) {
            revert('TransferHelper::safeApprove: approve failed');
        }
    }
}

