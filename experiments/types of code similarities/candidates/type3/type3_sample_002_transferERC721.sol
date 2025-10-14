// Type 3 Candidate for: ref_sample_002_transferERC721.sol
// Structural Modification: Reorder vault cleanup, extract interface

function transferERC721(
    address token,
    address to,
    uint256 tokenId
) external override onlyOwner {
    // Extract interface
    IERC721 nftToken = IERC721(token);
    
    // validate ownership
    require(
        nftToken.ownerOf(tokenId) == address(this),
        "UniversalVaultV2: vault not owner of nft"
    );
    require(
        !_lockedERC721s[token].contains(tokenId),
        "NFT is locked. Unlock first."
    );

    // Cleanup vault tracking first (reordered)
    _vaultERC721s[token].remove(tokenId);
    if (_vaultERC721s[token].length() == 0) {
        _vaultERC721Types.remove(token);
    }

    // perform transfer
    nftToken.safeTransferFrom(address(this), to, tokenId);
}
