// Extracted from: basic_contracts/sample_001.sol
// Contract: Forwarder  
// Function: flushTokens
// Lines: 230-243

function flushTokens(address tokenContractAddress) external onlyParent {
    ERC20Interface instance = ERC20Interface(tokenContractAddress);
    address forwarderAddress = address(this);
    uint256 forwarderBalance = instance.balanceOf(forwarderAddress);
    if (forwarderBalance == 0) {
        return;
    }

    TransferHelper.safeTransfer(
        tokenContractAddress,
        parentAddress,
        forwarderBalance
    );
}

