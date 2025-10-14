// Type 4 Candidate for: ref_sample001_constructor_factory.sol
// Functional Similarity: Same initialization, with validation

constructor(address _implementationAddress) {
    require(_implementationAddress != address(0), "Invalid implementation");
    address impl = _implementationAddress;
    implementationAddress = impl;
}

