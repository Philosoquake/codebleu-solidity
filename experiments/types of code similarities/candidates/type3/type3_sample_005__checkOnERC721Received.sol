// Type 3 Candidate for: ref_sample_005__checkOnERC721Received.sol
// Structural Modification: Early EOA return, extract selector validation, separate error paths

function _checkOnERC721Received(
    address from,
    address to,
    uint256 tokenId,
    bytes memory _data
) private returns (bool) {
    // Validate recipient type
    bool recipientIsContract = to.isContract();
    
    // Early return for EOA
    if (!recipientIsContract) {
        return true;
    }
    
    // Contract recipient - prepare receiver call
    address messageSender = _msgSender();
    bytes4 expectedSelector = IERC721ReceiverUpgradeable.onERC721Received.selector;
    
    // Attempt receiver call
    try IERC721ReceiverUpgradeable(to).onERC721Received(messageSender, from, tokenId, _data) returns (bytes4 retval) {
        bool selectorMatches = (retval == expectedSelector);
        return selectorMatches;
    } catch (bytes memory reason) {
        // Handle error with extracted reason analysis
        uint256 errorReasonLength = reason.length;
        bool hasNoReason = (errorReasonLength == 0);
        
        if (hasNoReason) {
            revert("ERC721: transfer to non ERC721Receiver implementer");
        } else {
            // Extract error data for assembly
            bytes memory errorBytes = reason;
            uint256 errorSize;
            
            assembly {
                errorSize := mload(errorBytes)
            }
            
            assembly {
                revert(add(32, errorBytes), errorSize)
            }
        }
    }
}

