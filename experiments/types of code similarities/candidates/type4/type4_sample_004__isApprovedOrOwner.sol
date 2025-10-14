// Type 4 Candidate for: ref_sample_004__isApprovedOrOwner.sol
// Functional Similarity: Same authorization logic, sequential checks with renamed variables

function _isApprovedOrOwner(address spndr, uint256 id)
    internal
    view
    virtual
    returns (bool)
{
    // Validate token existence
    bool exists = _exists(id);
    require(exists, "ERC721: operator query for nonexistent token");
    
    // Extract owner
    address own = ERC721.ownerOf(id);
    
    // Check owner match
    bool isOwn = (spndr == own);
    if (isOwn) {
        return true;
    }
    
    // Check specific approval
    address appr = getApproved(id);
    bool isAppr = (appr == spndr);
    if (isAppr) {
        return true;
    }
    
    // Check operator approval
    bool isOp = isApprovedForAll(own, spndr);
    return isOp;
}

