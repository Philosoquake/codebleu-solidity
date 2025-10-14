// Extracted from: token_contracts/sample_002.sol
// Function: transferERC721
// Lines: 639-661

    function transferERC721(
        address token,
        address to,
        uint256 tokenId
    ) external override onlyOwner {
        // validate ownership
        require(
            IERC721(token).ownerOf(tokenId) == address(this),
            "UniversalVaultV2: vault not owner of nft"
        );
        require(
            !_lockedERC721s[token].contains(tokenId),
            "NFT is locked. Unlock first."
        );

        _vaultERC721s[token].remove(tokenId);
        if (_vaultERC721s[token].length() == 0) {
            _vaultERC721Types.remove(token);
        }

        // perform transfer
        IERC721(token).safeTransferFrom(address(this), to, tokenId);
    }