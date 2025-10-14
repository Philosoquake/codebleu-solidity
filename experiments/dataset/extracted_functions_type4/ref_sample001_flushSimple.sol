// Extracted from: basic_contracts/sample_001.sol
// Contract: Forwarder
// Function: flush (simplified version for Type 4)
// Lines: 248-258

function flush() public {
    uint256 value = address(this).balance;

    if (value == 0) {
        return;
    }

    (bool success, ) = parentAddress.call{ value: value }('');
    require(success, 'Flush failed');
    emit ForwarderDeposited(msg.sender, value, msg.data);
}

