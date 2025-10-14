// Type 3 Candidate for: ref_sample_004__transfer.sol
// Structural Modification: Extract ownership validation, separate balance operations, reorder approval clearing

function _transfer(
    address from,
    address to,
    uint256 tokenId
) internal virtual {
    // Validate ownership
    address tokenOwner = ERC721.ownerOf(tokenId);
    bool fromIsOwner = (tokenOwner == from);
    require(fromIsOwner, "ERC721: transfer of token that is not own");
    
    // Validate recipient
    address zeroAddress = address(0);
    bool toIsZero = (to == zeroAddress);
    require(!toIsZero, "ERC721: transfer to the zero address");

    // Execute pre-transfer hook
    _beforeTokenTransfer(from, to, tokenId);

    // Update balances separately
    uint256 senderBalance = _balances[from];
    uint256 recipientBalance = _balances[to];
    
    _balances[from] = senderBalance - 1;
    _balances[to] = recipientBalance + 1;

    // Clear approvals (moved after balance update)
    address noApproval = address(0);
    _approve(noApproval, tokenId);
    
    // Update token ownership
    _owners[tokenId] = to;

    // Emit transfer event
    emit Transfer(from, to, tokenId);
}

