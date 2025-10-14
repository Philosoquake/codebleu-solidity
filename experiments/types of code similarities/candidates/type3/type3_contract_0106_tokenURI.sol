// Type 3 Candidate for: ref_contract_0106_tokenURI.sol
// Structural Modification: Extract baseURI early, use explicit if-else

function tokenURI(uint256 tokenId)
    public
    view
    virtual
    override
    returns (string memory)
{
    require(
        _exists(tokenId),
        "ERC721Metadata: URI query for nonexistent token"
    );

    // Extract baseURI early
    string memory baseURI = _baseURI();
    
    // Use explicit if-else instead of ternary
    if (bytes(baseURI).length > 0) {
        return string(abi.encodePacked(baseURI, tokenId.toString()));
    } else {
        return "";
    }
}
