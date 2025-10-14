// Type 3 Candidate for: ref_contract_0106__transfer.sol
// Structural Modification: Extract owner check, reorder approval clearing

function _transfer(
    address from,
    address to,
    uint256 tokenId
) internal virtual {
    // Extract owner check
    address owner = ERC721.ownerOf(tokenId);
    require(
        owner == from,
        "ERC721: transfer of token that is not own"
    );
    require(to != address(0), "ERC721: transfer to the zero address");

    _beforeTokenTransfer(from, to, tokenId);

    // Update balances first
    _balances[from] -= 1;
    _balances[to] += 1;
    _owners[tokenId] = to;

    // Clear approvals after balance update (reordered)
    _approve(address(0), tokenId);

    emit Transfer(from, to, tokenId);
}
