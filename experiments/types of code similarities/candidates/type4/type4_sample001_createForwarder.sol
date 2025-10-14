// Type 4 Candidate for: ref_sample001_createForwarder.sol
// Functional Similarity: Same forwarder creation, different salt derivation approach

function createForwarder(address parent, bytes32 salt) external {
    bytes32 combinedData = abi.encodePacked(parent, salt);
    bytes32 finalSalt = keccak256(combinedData);

    address payable forwarderClone = createClone(implementationAddress, finalSalt);
    Forwarder(forwarderClone).init(parent);
    
    emit ForwarderCreated(forwarderClone, parent);
}

