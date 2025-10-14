// Type 3 Candidate for: ref_sample001_safeTransferETH.sol
// Structural Modifications: Extract empty bytes, split call, separate error handling

function safeTransferETH(address to, uint256 value) internal {
    bytes memory emptyData = new bytes(0);
    (bool success, ) = to.call{value: value}(emptyData);
    
    bool failed = !success;
    if (failed) {
        revert('TransferHelper::safeTransferETH: ETH transfer failed');
    }
}

