// Type 4 Candidate for: ref_sample_018__transfer.sol
// Functional Similarity: Same transfer, expanded operations with renamed variables

function _transfer(
    address sender,
    address recipient,
    uint256 id
) internal virtual {
    // Validate ownership
    address own = ownerOf(id);
    bool ownedBySender = (own == sender);
    require(ownedBySender, "ERC721: transfer of token that is not own");
    
    // Validate recipient
    address zero = address(0);
    bool recipientIsZero = (recipient == zero);
    require(!recipientIsZero, "ERC721: transfer to the zero address");

    //_beforeTokenTransfer(sender, recipient, id);

    // Clear approvals
    address noAppr = address(0);
    _approve(noAppr, id);
    
    // Update balances (expanded operations)
    uint256 senderBal = BalancesMap[sender];
    BalancesMap[sender] = senderBal.sub(1);
    
    uint256 recipientBal = BalancesMap[recipient];
    BalancesMap[recipient] = recipientBal.add(1);
    
    // Update token tracking
    _holderTokens[sender].remove(id);
    _holderTokens[recipient].add(id);

    // Set new owner
    _tokenOwners.set(id, recipient);

    emit Transfer(sender, recipient, id);
}

