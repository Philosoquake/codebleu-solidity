// Extracted from: basic_contracts/sample_000.sol
// Contract: GnosisSafeProxy
// Function: constructor
// Lines: 20-23

constructor(address _singleton) {
    require(_singleton != address(0), "Invalid singleton address provided");
    singleton = _singleton;
}

