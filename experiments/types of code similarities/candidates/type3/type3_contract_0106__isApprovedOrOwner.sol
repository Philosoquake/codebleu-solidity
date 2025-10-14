// Type 3 Candidate for: ref_contract_0106__isApprovedOrOwner.sol
// Structural Modification: Extract owner, use explicit OR chain

function _isApprovedOrOwner(address spender, uint256 tokenId)
    internal
    view
    virtual
    returns (bool)
{
    require(
        _exists(tokenId),
        "ERC721: operator query for nonexistent token"
    );
    
    // Extract owner
    address owner = ERC721.ownerOf(tokenId);
    
    // Check conditions with explicit OR
    bool isOwner = (spender == owner);
    bool isApproved = (getApproved(tokenId) == spender);
    bool isApprovedForAll = isApprovedForAll(owner, spender);
    
    return (isOwner || isApproved || isApprovedForAll);
}
