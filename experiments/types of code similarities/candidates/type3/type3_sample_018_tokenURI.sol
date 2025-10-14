// Type 3 Candidate for: ref_sample_018_tokenURI.sol
// Structural Modification: Extract URI checks, use explicit conditionals, add intermediate string operations

function tokenURI(uint256 tokenId)
    public
    override
    view
    returns (string memory)
{
    // Validate token exists
    bool tokenExists = _exists(tokenId);
    require(tokenExists, "ERC721Metadata: URI query for nonexistent token");

    // Get token-specific URI
    string memory specificTokenURI = _tokenURIs[tokenId];
    string memory baseURIValue = _baseURI;
    
    // Check base URI length
    bytes memory baseURIBytes = bytes(baseURIValue);
    uint256 baseURILength = baseURIBytes.length;
    bool hasBaseURI = (baseURILength > 0);
    
    // Case 1: No base URI - return token URI directly
    if (!hasBaseURI) {
        return specificTokenURI;
    }
    
    // Check if token has specific URI
    bytes memory tokenURIBytes = bytes(specificTokenURI);
    uint256 tokenURILength = tokenURIBytes.length;
    bool hasTokenURI = (tokenURILength > 0);
    
    // Case 2: Both exist - return token URI (takes precedence)
    if (hasTokenURI) {
        return specificTokenURI;
    }
    
    // Case 3: Only base URI - concatenate with token ID
    string memory tokenIdString = tokenId.toString();
    bytes memory concatenated = abi.encodePacked(baseURIValue, tokenIdString);
    string memory finalURI = string(concatenated);
    return finalURI;
}

