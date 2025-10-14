// Type 3 Candidate for: ref_contract_0107__checkOnERC721Received.sol
// Structural Modification: Early return for EOA, extract selector, separate error handling

function _checkOnERC721Received(
    address from,
    address to,
    uint256 tokenId,
    bytes memory _data
) private returns (bool) {
    // Check if recipient is contract
    bool recipientIsContract = to.isContract();
    
    // Early return for EOA (externally owned account)
    if (!recipientIsContract) {
        return true;
    }
    
    // Prepare receiver call
    address sender = _msgSender();
    bytes4 expectedSelector = IERC721Receiver.onERC721Received.selector;
    
    // Try calling receiver interface
    try IERC721Receiver(to).onERC721Received(sender, from, tokenId, _data) returns (bytes4 retval) {
        bool selectorMatches = (retval == expectedSelector);
        return selectorMatches;
    } catch (bytes memory reason) {
        // Extract error reason length
        uint256 errorLength = reason.length;
        bool hasCustomError = (errorLength > 0);
        
        if (!hasCustomError) {
            revert("ERC721: transfer to non ERC721Receiver implementer");
        } else {
            // Bubble up custom error
            bytes memory errorData = reason;
            assembly {
                let errorSize := mload(errorData)
                revert(add(32, errorData), errorSize)
            }
        }
    }
}

