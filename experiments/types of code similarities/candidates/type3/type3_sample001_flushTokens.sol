// Type 3 Candidate for: ref_sample001_flushTokens.sol
// Structural Modifications: Extract interface call, split balance check, reorder logic

function flushTokens(address tokenContractAddress) external onlyParent {
    address thisContract = address(this);
    ERC20Interface tokenInstance = ERC20Interface(tokenContractAddress);
    
    uint256 tokenBalance = tokenInstance.balanceOf(thisContract);
    
    bool hasTokens = tokenBalance > 0;
    if (!hasTokens) {
        return;
    }
    
    address recipient = parentAddress;
    address tokenAddress = tokenContractAddress;
    uint256 transferAmount = tokenBalance;
    
    TransferHelper.safeTransfer(
        tokenAddress,
        recipient,
        transferAmount
    );
}

