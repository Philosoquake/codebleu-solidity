// Extracted from: basic_contracts/sample_000.sol
// Contract: GnosisSafeProxyFactory
// Function: proxyCreationCode
// Lines: 72-74

function proxyCreationCode() public pure returns (bytes memory) {
    return type(GnosisSafeProxy).creationCode;
}

