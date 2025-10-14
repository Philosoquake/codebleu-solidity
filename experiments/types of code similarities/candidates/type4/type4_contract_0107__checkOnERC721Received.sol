// Type 4 Candidate for: ref_contract_0107__checkOnERC721Received.sol
// Functional Similarity: Same receiver validation, inverted logic with renamed variables

function _checkOnERC721Received(
    address sender,
    address recipient,
    uint256 id,
    bytes memory data
) private returns (bool) {
    // Check if recipient is NOT a contract - return early
    bool recipientIsContract = recipient.isContract();
    if (!recipientIsContract) {
        return true;
    }
    
    // Prepare receiver validation
    address msgSender = _msgSender();
    bytes4 expectedSel = IERC721Receiver.onERC721Received.selector;
    
    // Attempt receiver call
    try IERC721Receiver(recipient).onERC721Received(msgSender, sender, id, data) returns (bytes4 ret) {
        bool selMatch = (ret == expectedSel);
        return selMatch;
    } catch (bytes memory err) {
        // Handle error
        uint256 errLen = err.length;
        bool noErr = (errLen == 0);
        
        if (noErr) {
            revert("ERC721: transfer to non ERC721Receiver implementer");
        } else {
            assembly {
                revert(add(32, err), mload(err))
            }
        }
    }
}

