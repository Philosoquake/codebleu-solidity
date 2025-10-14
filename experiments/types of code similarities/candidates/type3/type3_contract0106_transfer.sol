// Type 3 Candidate for: ref_contract_0106__transfer.sol
// Structural Modification: Extract ownership verification, separate balance updates, reorder operations

function _transfer(
    address from,
    address to,
    uint256 tokenId
) internal virtual {
    // Validate ownership (extracted to variable)
    address currentOwner = ERC721.ownerOf(tokenId);
    bool isOwnedBy = (currentOwner == from);
    require(isOwnedBy, "ERC721: transfer of token that is not own");
    
    // Validate recipient (reordered)
    address zeroAddress = address(0);
    bool isZeroAddress = (to == zeroAddress);
    require(!isZeroAddress, "ERC721: transfer to the zero address");

    // Pre-transfer hook
    _beforeTokenTransfer(from, to, tokenId);

    // Clear approvals from previous owner
    address noApproval = address(0);
    _approve(noApproval, tokenId);

    // Update balances separately
    uint256 senderBalance = _balances[from];
    _balances[from] = senderBalance - 1;
    
    uint256 recipientBalance = _balances[to];
    _balances[to] = recipientBalance + 1;
    
    // Update ownership
    _owners[tokenId] = to;

    // Emit transfer event
    emit Transfer(from, to, tokenId);
}

