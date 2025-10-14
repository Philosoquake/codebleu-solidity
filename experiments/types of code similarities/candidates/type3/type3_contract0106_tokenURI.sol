// Type 3 Candidate for: ref_contract_0106_tokenURI.sol
// Structural Modification: Extract existence check, use explicit variables, change concatenation logic

function tokenURI(uint256 tokenId)
    public
    view
    virtual
    override
    returns (string memory)
{
    // Validate token existence
    bool tokenExists = _exists(tokenId);
    require(tokenExists, "ERC721Metadata: URI query for nonexistent token");

    // Get base URI
    string memory baseURI = _baseURI();
    bytes memory baseURIBytes = bytes(baseURI);
    uint256 baseURILength = baseURIBytes.length;
    
    // Check if base URI exists
    bool hasBaseURI = (baseURILength > 0);
    
    if (hasBaseURI) {
        // Convert token ID to string
        string memory tokenIdString = tokenId.toString();
        // Concatenate base URI and token ID
        string memory fullURI = string(abi.encodePacked(baseURI, tokenIdString));
        return fullURI;
    }
    
    return "";
}

