// Type 4 Candidate for: ref_sample_002_rescueERC20.sol
// Functional Similarity: Same rescue logic, while loop with renamed variables

function rescueERC20(address[] calldata tokenList, address dest)
    external
    override
    onlyShutdown
{
    // Validate caller is controller
    address ctrl = Powered.getPowerController();
    bool isCtrl = (msg.sender == ctrl);
    require(isCtrl, "RewardPool: only controller can withdraw after shutdown");

    // Check recipient is valid
    address zero = address(0);
    bool validDest = (dest != zero);
    require(validDest, "RewardPool: recipient not defined");

    // Transfer tokens using while loop
    uint256 idx = 0;
    uint256 count = tokenList.length;
    
    while (idx < count) {
        // Extract token address
        address tok = tokenList[idx];
        
        // Get token balance
        uint256 bal = IERC20(tok).balanceOf(address(this));
        
        // Execute transfer
        TransferHelper.safeTransfer(tok, dest, bal);
        
        idx = idx + 1;
    }
}

