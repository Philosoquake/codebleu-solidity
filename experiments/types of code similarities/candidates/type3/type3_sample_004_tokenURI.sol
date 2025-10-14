// Type 3 Candidate for: ref_sample_004_tokenURI.sol
// Structural Modification: Extract URI operations, use explicit if-else, add intermediate variables

function tokenURI(uint256 tokenId)
    public
    view
    virtual
    override
    returns (string memory)
{
    // Validate token existence
    bool exists = _exists(tokenId);
    require(exists, "ERC721Metadata: URI query for nonexistent token");

    // Get base URI
    string memory baseURI = _baseURI();
    bytes memory baseURIBytes = bytes(baseURI);
    uint256 uriLength = baseURIBytes.length;
    
    // Check if base URI is set
    bool hasBaseURI = (uriLength > 0);
    
    if (hasBaseURI) {
        // Convert token ID and concatenate
        string memory tokenString = tokenId.toString();
        bytes memory concatenated = abi.encodePacked(baseURI, tokenString);
        string memory fullURI = string(concatenated);
        return fullURI;
    } else {
        // Return empty string
        string memory emptyString = "";
        return emptyString;
    }
}

