// Type 3 Candidate for: ref_sample_002__checkOnERC721Received.sol
// Structural Modification: Extract selector preparation, separate call logic, add explicit checks

function _checkOnERC721Received(address from, address to, uint256 tokenId, bytes memory _data)
    private returns (bool)
{
    // Early return for non-contracts
    bool recipientIsContract = to.isContract();
    if (!recipientIsContract) {
        return true;
    }
    
    // Prepare receiver call data
    bytes4 receiverSelector = IERC721Receiver(to).onERC721Received.selector;
    address sender = _msgSender();
    bytes memory callData = abi.encodeWithSelector(
        receiverSelector,
        sender,
        from,
        tokenId,
        _data
    );
    
    // Execute call
    string memory errorMsg = "ERC721: transfer to non ERC721Receiver implementer";
    bytes memory returndata = to.functionCall(callData, errorMsg);
    
    // Decode and verify return value
    bytes4 retval = abi.decode(returndata, (bytes4));
    bytes4 expectedValue = _ERC721_RECEIVED;
    bool isValidReceiver = (retval == expectedValue);
    
    return isValidReceiver;
}

