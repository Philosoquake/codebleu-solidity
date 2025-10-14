// Type 3 Candidate for: ref_sample_005_adminAccountMigration.sol
// Structural Modification: Convert loop to while, extract validation checks, separate migration logic

function adminAccountMigration(
    uint256[] calldata ownedTokenIds,
    address originalAddress,
    address payable newAddress,
    bytes calldata signature
) public onlyOperator {
    // Verify migration authorization
    originalAddress.requireAuthorizedAccountMigration(newAddress, signature);

    // Migrate tokens using while loop
    uint256 tokenCount = ownedTokenIds.length;
    uint256 index = 0;
    
    while (index < tokenCount) {
        uint256 tokenId = ownedTokenIds[index];
        
        // Check token validity and ownership
        bool tokenExists = _exists(tokenId);
        bool isOwnedByOriginal = (ownerOf(tokenId) == originalAddress);
        bool canMigrate = tokenExists && isOwnedByOriginal;
        
        if (canMigrate) {
            // Execute transfer
            _transfer(originalAddress, newAddress, tokenId);
            // Emit migration event
            emit NFTOwnerMigrated(tokenId, originalAddress, newAddress);
        }
        
        index = index + 1;
    }

    // Handle creator migration
    bool originalIsOwner = (owner == originalAddress);
    if (originalIsOwner) {
        owner = newAddress;
        emit CreatorMigrated(originalAddress, newAddress);
    }
}

