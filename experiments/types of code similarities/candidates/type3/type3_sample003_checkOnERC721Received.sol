// Type 3 Candidate for: ref_sample_003__checkOnERC721Received.sol
// Structural Modification: Invert contract check, extract selector, separate error handling paths

function _checkOnERC721Received(
    address from,
    address to,
    uint256 tokenId,
    bytes memory _data
) private returns (bool) {
    // Check if recipient is EOA
    bool toIsContract = to.isContract();
    
    if (!toIsContract) {
        // EOA can always receive - early return
        return true;
    }
    
    // Recipient is contract - verify receiver interface
    bytes4 receiverSelector = IERC721Receiver.onERC721Received.selector;
    address sender = _msgSender();
    
    try IERC721Receiver(to).onERC721Received(sender, from, tokenId, _data) returns (bytes4 retval) {
        // Verify selector matches
        bool selectorValid = (retval == receiverSelector);
        return selectorValid;
    } catch (bytes memory reason) {
        // Extract error reason length
        uint256 reasonLength = reason.length;
        bool hasReason = (reasonLength == 0);
        
        if (hasReason) {
            revert(); // ERC721: transfer to non ERC721Receiver implementation
        } else {
            // Bubble up custom revert reason
            bytes memory errorData = reason;
            assembly {
                let size := mload(errorData)
                revert(add(32, errorData), size)
            }
        }
    }
}

