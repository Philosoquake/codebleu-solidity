// Type 3 Candidate for: ref_contract_0105_msgSender.sol
// Structural Modification: Extract length calculation, reorder return statement

function msgSender()
    internal
    view
    returns (address payable sender)
{
    if (msg.sender == address(this)) {
        bytes memory array = msg.data;
        // Extract length calculation
        uint256 index = msg.data.length;
        
        assembly {
            // Load the 32 bytes word from memory with the address on the lower 20 bytes, and mask those.
            sender := and(
                mload(add(array, index)),
                0xffffffffffffffffffffffffffffffffffffffff
            )
        }
        
        return sender;
    } else {
        sender = payable(msg.sender);
        return sender;
    }
}
