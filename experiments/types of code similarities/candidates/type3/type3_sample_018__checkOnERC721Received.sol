// Type 3 Candidate for: ref_sample_018__checkOnERC721Received.sol
// Structural Modification: Extract selector building, separate call execution, use intermediate decoding

function _checkOnERC721Received(
    address from,
    address to,
    uint256 tokenId,
    bytes memory _data
) private returns (bool) {
    // Check recipient type
    bool recipientIsContract = to.isContract();
    
    if (!recipientIsContract) {
        return true;
    }
    
    // Build receiver call data
    address sender = _msgSender();
    bytes4 receiverSelector = IERC721Receiver(to).onERC721Received.selector;
    bytes memory callData = abi.encodeWithSelector(
        receiverSelector,
        sender,
        from,
        tokenId,
        _data
    );
    
    // Execute call
    string memory errorMessage = "ERC721: transfer to non ERC721Receiver implementer";
    bytes memory callReturndata = to.functionCall(callData, errorMessage);
    
    // Decode and validate return value
    bytes4 returnedSelector = abi.decode(callReturndata, (bytes4));
    bytes4 expectedSelector = _ERC721_RECEIVED;
    bool selectorsMatch = (returnedSelector == expectedSelector);
    
    return selectorsMatch;
}

