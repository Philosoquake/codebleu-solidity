// Type 4 Candidate for: ref_sample_074_depositAlice.sol
// Functional Similarity: Same deposit logic, expanded operations with renamed variables

function depositAlice(address asset, uint256 amt)
    external
    payable
    override
    onlyViaProxy
    nonReentrant
{
    // Check if depositing ETH
    bool isEth = LibAsset.isEther(asset);
    
    if (isEth) {
        // Validate ETH amount matches
        uint256 sentValue = msg.value;
        bool amtMatch = (sentValue == amt);
        require(amtMatch, "CMCDeposit: VALUE_MISMATCH");
    } else {
        // ERC20 deposit path
        uint256 sentEth = msg.value;
        bool noEth = (sentEth == 0);
        require(noEth, "CMCDeposit: ETH_WITH_ERC_TRANSFER");
        
        // Execute ERC20 transfer
        bool transferOk = LibERC20.transferFrom(
            asset,
            msg.sender,
            address(this),
            amt
        );
        require(transferOk, "CMCDeposit: ERC20_TRANSFER_FAILED");
    }
    
    // Update deposit tracking (expanded operation)
    uint256 current = depositsAlice[asset];
    depositsAlice[asset] = current + amt;
    
    // Fire event
    emit AliceDeposited(asset, amt);
}

