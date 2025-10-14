// Type 4 Candidate for: ref_sample_004__beforeTokenTransfer.sol
// Functional Similarity: Same enumeration logic, explicit type checks with renamed variables

function _beforeTokenTransfer(
    address sender,
    address recipient,
    uint256 id
) internal virtual override {
    super._beforeTokenTransfer(sender, recipient, id);

    // Determine transfer type
    address zero = address(0);
    bool isMint = (sender == zero);
    bool isBurn = (recipient == zero);
    bool sameAddr = (sender == recipient);
    
    // Handle minting
    if (isMint) {
        _addTokenToAllTokensEnumeration(id);
    } else {
        bool shouldRemove = !sameAddr;
        if (shouldRemove) {
            _removeTokenFromOwnerEnumeration(sender, id);
        }
    }
    
    // Handle burning
    if (isBurn) {
        _removeTokenFromAllTokensEnumeration(id);
    } else {
        bool shouldAdd = !sameAddr;
        if (shouldAdd) {
            _addTokenToOwnerEnumeration(recipient, id);
        }
    }
}

