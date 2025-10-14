// Type 3 Candidate for: ref_contract_0105__checkOnERC721Received.sol
// Structural Modification: Extract selector, reorder assembly block

function _checkOnERC721Received(
    address from,
    address to,
    uint256 tokenId,
    bytes memory _data
) private returns (bool) {
    if (to.isContract()) {
        // Extract expected selector
        bytes4 expectedSelector = IERC721Receiver.onERC721Received.selector;
        
        try IERC721Receiver(to).onERC721Received(_msgSender(), from, tokenId, _data) returns (bytes4 retval) {
            return retval == expectedSelector;
        } catch (bytes memory reason) {
            if (reason.length == 0) {
                revert(); // ERC721: transfer to non ERC721Receiver implementation
            } else {
                assembly {
                    revert(add(32, reason), mload(reason))
                }
            }
        }
    } else {
        return true;
    }
}
