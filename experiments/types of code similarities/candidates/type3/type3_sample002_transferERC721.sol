// Type 3 Candidate for: ref_sample_002_transferERC721.sol
// Structural Modification: Extract ownership check, separate lock validation, reorder cleanup logic

function transferERC721(
    address token,
    address to,
    uint256 tokenId
) external override onlyOwner {
    // Extract contract interface
    IERC721 nftContract = IERC721(token);
    address vaultAddress = address(this);
    
    // Validate vault owns the NFT
    address currentOwner = nftContract.ownerOf(tokenId);
    bool vaultIsOwner = (currentOwner == vaultAddress);
    require(vaultIsOwner, "UniversalVaultV2: vault not owner of nft");
    
    // Check if NFT is locked
    bool isLocked = _lockedERC721s[token].contains(tokenId);
    require(!isLocked, "NFT is locked. Unlock first.");

    // Remove from vault tracking (reordered)
    bool removed = _vaultERC721s[token].remove(tokenId);
    
    // Check if this was the last NFT of this type
    uint256 remainingCount = _vaultERC721s[token].length();
    bool noMoreOfThisType = (remainingCount == 0);
    
    if (noMoreOfThisType) {
        _vaultERC721Types.remove(token);
    }

    // Execute transfer
    nftContract.safeTransferFrom(vaultAddress, to, tokenId);
}

