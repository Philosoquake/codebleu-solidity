// Extracted from: basic_contracts/sample_001.sol
// Contract: TransferHelper (library)
// Function: safeTransferETH
// Lines: 160-163

function safeTransferETH(address to, uint256 value) internal {
    (bool success, ) = to.call{value: value}(new bytes(0));
    require(success, 'TransferHelper::safeTransferETH: ETH transfer failed');
}

