// Type 4 Candidate for: ref_contract_0106__isApprovedOrOwner.sol
// Functional Similarity: Same authorization check, sequential validation with renamed variables

function _isApprovedOrOwner(address addr, uint256 id)
    internal
    view
    virtual
    returns (bool)
{
    // Check token existence
    bool exists = _exists(id);
    require(exists, "ERC721: operator query for nonexistent token");
    
    // Get token owner
    address tokenOwner = ERC721.ownerOf(id);
    
    // Check if addr is the owner
    bool ownerMatch = (addr == tokenOwner);
    if (ownerMatch) {
        return true;
    }
    
    // Check if addr is approved for this specific token
    address approved = getApproved(id);
    bool approvedMatch = (approved == addr);
    if (approvedMatch) {
        return true;
    }
    
    // Check if addr is approved for all owner's tokens
    bool approvedForAll = isApprovedForAll(tokenOwner, addr);
    return approvedForAll;
}

