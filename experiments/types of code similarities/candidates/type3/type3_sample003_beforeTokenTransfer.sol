// Type 3 Candidate for: ref_sample_003__beforeTokenTransfer.sol
// Structural Modification: Extract type determination, use switch-like logic, separate enumeration updates

function _beforeTokenTransfer(
    address from,
    address to,
    uint256 tokenId
) internal virtual override {
    super._beforeTokenTransfer(from, to, tokenId);

    // Determine transaction type
    address zeroAddr = address(0);
    bool fromIsZero = (from == zeroAddr);
    bool toIsZero = (to == zeroAddr);
    bool addressesMatch = (from == to);
    
    // Handle "from" side enumeration
    if (fromIsZero) {
        // Minting case
        _addTokenToAllTokensEnumeration(tokenId);
    } else {
        // Transfer/burn case
        bool shouldRemoveFromOwner = !addressesMatch;
        if (shouldRemoveFromOwner) {
            _removeTokenFromOwnerEnumeration(from, tokenId);
        }
    }
    
    // Handle "to" side enumeration
    if (toIsZero) {
        // Burning case
        _removeTokenFromAllTokensEnumeration(tokenId);
    } else {
        // Transfer/mint case
        bool shouldAddToOwner = !addressesMatch;
        if (shouldAddToOwner) {
            _addTokenToOwnerEnumeration(to, tokenId);
        }
    }
}

