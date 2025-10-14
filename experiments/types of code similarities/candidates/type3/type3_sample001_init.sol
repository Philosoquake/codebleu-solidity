// Type 3 Candidate for: ref_sample001_init.sol
// Structural Modifications: Invert control flow, separate balance check, add local variables

function init(address _parentAddress) external onlyUninitialized {
    address parent = _parentAddress;
    parentAddress = parent;
    
    uint256 currentBalance = address(this).balance;
    bool shouldForward = currentBalance > 0;
    
    if (!shouldForward) {
        return;
    }
    
    address destination = parentAddress;
    uint256 amountToSend = currentBalance;
    
    (bool transferSuccess, ) = destination.call{ value: amountToSend }('');
    if (!transferSuccess) {
        revert('Flush failed');
    }
    
    // Event emission with forwarder as sender since original sender context is lost
    emit ForwarderDeposited(address(this), amountToSend, msg.data);
}

