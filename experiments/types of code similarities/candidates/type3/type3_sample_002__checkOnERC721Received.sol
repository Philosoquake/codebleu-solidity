// Type 3 Candidate for: ref_sample_002__checkOnERC721Received.sol
// Structural Modification: Extract selector early

function _checkOnERC721Received(address from, address to, uint256 tokenId, bytes memory _data)
    private returns (bool)
{
    if (!to.isContract()) {
        return true;
    }
    
    // Extract selector
    bytes4 selector = IERC721Receiver(to).onERC721Received.selector;
    
    bytes memory returndata = to.functionCall(abi.encodeWithSelector(
        selector,
        _msgSender(),
        from,
        tokenId,
        _data
    ), "ERC721: transfer to non ERC721Receiver implementer");
    
    bytes4 retval = abi.decode(returndata, (bytes4));
    return (retval == _ERC721_RECEIVED);
}
