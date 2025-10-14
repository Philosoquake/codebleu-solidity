// Type 3 Candidate for: ref_sample001_flush.sol
// Structural Modifications: Add intermediate variable for balance, restructure slightly

function flush() public {
    uint256 balance = address(this).balance;

    if (balance == 0) {
        return;
    }

    (bool success, ) = parentAddress.call{ value: balance }('');
    require(success, 'Flush failed');
    emit ForwarderDeposited(msg.sender, balance, msg.data);
}

