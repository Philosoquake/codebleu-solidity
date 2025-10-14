// Type 3 Candidate for: ref_sample_006__checkOnERC721Received.sol
// Structural Modification: Extract contract detection, use explicit selector variable, change error flow

function _checkOnERC721Received(
    address from,
    address to,
    uint256 tokenId,
    bytes memory _data
) private returns (bool) {
    // Detect if recipient is contract
    bool toIsContract = to.isContract();
    
    // Handle EOA case
    if (!toIsContract) {
        return true;
    }
    
    // Handle contract case - prepare call
    address sender = _msgSender();
    bytes4 receiverSelector = IERC721Receiver.onERC721Received.selector;
    
    // Call receiver interface
    try IERC721Receiver(to).onERC721Received(sender, from, tokenId, _data) returns (bytes4 retval) {
        bool isValidSelector = (retval == receiverSelector);
        return isValidSelector;
    } catch (bytes memory reason) {
        // Extract and handle error
        uint256 reasonLen = reason.length;
        
        if (reasonLen == 0) {
            revert("ERC721: transfer to non ERC721Receiver implementer");
        } else {
            // Bubble custom error
            bytes memory err = reason;
            uint256 errSize;
            
            assembly {
                errSize := mload(err)
            }
            
            assembly {
                revert(add(32, err), errSize)
            }
        }
    }
}

