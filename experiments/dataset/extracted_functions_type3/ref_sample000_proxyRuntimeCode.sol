// Extracted from: basic_contracts/sample_000.sol
// Contract: GnosisSafeProxyFactory
// Function: proxyRuntimeCode
// Lines: 67-69

function proxyRuntimeCode() public pure returns (bytes memory) {
    return type(GnosisSafeProxy).runtimeCode;
}

