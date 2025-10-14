// Type 4 Candidate for: ref_sample_003_msgSender.sol
// Functional Similarity: Same sender extraction, explicit steps with renamed variables

function msgSender()
    internal
    view
    returns (address payable sender)
{
    address current = msg.sender;
    address self = address(this);
    
    // Check if meta-transaction
    bool isMeta = (current == self);
    
    if (isMeta) {
        // Extract sender from calldata
        bytes memory callData = msg.data;
        uint256 len = msg.data.length;
        uint256 pos = len;
        
        address extracted;
        assembly {
            // Load address from calldata end
            let word := mload(add(callData, pos))
            extracted := and(word, 0xffffffffffffffffffffffffffffffffffffffff)
        }
        
        sender = payable(extracted);
    } else {
        sender = payable(current);
    }
   
    return sender;
}

