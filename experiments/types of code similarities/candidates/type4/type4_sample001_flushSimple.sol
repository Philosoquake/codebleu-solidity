// Type 4 Candidate for: ref_sample001_flushSimple.sol
// Functional Similarity: Same flush logic, different structure and variable names

function flush() public {
    uint256 bal = address(this).balance;
    
    if (bal <= 0) {
        return;
    }
    
    address recipient = parentAddress;
    uint256 amount = bal;
    bytes memory callData = '';
    
    (bool ok, ) = recipient.call{ value: amount }(callData);
    require(ok, 'Flush failed');
    
    address sender = msg.sender;
    bytes memory data = msg.data;
    emit ForwarderDeposited(sender, amount, data);
}

