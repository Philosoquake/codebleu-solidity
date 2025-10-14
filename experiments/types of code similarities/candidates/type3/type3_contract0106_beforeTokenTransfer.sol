// Type 3 Candidate for: ref_contract_0106__beforeTokenTransfer.sol
// Structural Modification: Extract transaction type checks, separate enumeration logic, add intermediate booleans

function _beforeTokenTransfer(
    address from,
    address to,
    uint256 tokenId
) internal virtual override {
    super._beforeTokenTransfer(from, to, tokenId);

    // Determine transaction type
    address zero = address(0);
    bool isMinting = (from == zero);
    bool isBurning = (to == zero);
    bool sameAddress = (from == to);
    
    // Handle minting enumeration
    if (isMinting) {
        _addTokenToAllTokensEnumeration(tokenId);
    } else {
        // Handle transfer from previous owner
        bool shouldRemoveFromOwner = !sameAddress;
        if (shouldRemoveFromOwner) {
            _removeTokenFromOwnerEnumeration(from, tokenId);
        }
    }
    
    // Handle burning enumeration
    if (isBurning) {
        _removeTokenFromAllTokensEnumeration(tokenId);
    } else {
        // Handle transfer to new owner
        bool shouldAddToOwner = !sameAddress;
        if (shouldAddToOwner) {
            _addTokenToOwnerEnumeration(to, tokenId);
        }
    }
}

