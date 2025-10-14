// Type 3 Candidate for: ref_contract_0106__isApprovedOrOwner.sol
// Structural Modification: Split authorization checks, use intermediate variables, explicit returns

function _isApprovedOrOwner(address spender, uint256 tokenId)
    internal
    view
    virtual
    returns (bool)
{
    // Validate token exists
    bool tokenExists = _exists(tokenId);
    require(tokenExists, "ERC721: operator query for nonexistent token");
    
    // Get token owner
    address owner = ERC721.ownerOf(tokenId);
    
    // Check if spender is owner
    bool isOwner = (spender == owner);
    if (isOwner) {
        return true;
    }
    
    // Check if spender is approved for this token
    address approvedAddress = getApproved(tokenId);
    bool isApproved = (approvedAddress == spender);
    if (isApproved) {
        return true;
    }
    
    // Check if spender is approved for all owner's tokens
    bool isApprovedForAll = isApprovedForAll(owner, spender);
    return isApprovedForAll;
}

