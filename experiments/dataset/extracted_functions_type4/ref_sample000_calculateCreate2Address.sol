// Extracted from: basic_contracts/sample_000.sol
// Contract: GnosisSafeProxyFactory
// Function: calculateCreateProxyWithNonceAddress (adapted as calculateCreate2Address)
// Lines: 138-145

function calculateCreate2Address(address singleton, bytes memory initializer, uint256 saltNonce) public view returns (address) {
    bytes32 salt = keccak256(abi.encodePacked(keccak256(initializer), saltNonce));
    bytes memory bytecode = abi.encodePacked(type(GnosisSafeProxy).creationCode, uint256(uint160(singleton)));
    bytes32 hash = keccak256(abi.encodePacked(bytes1(0xff), address(this), salt, keccak256(bytecode)));
    return address(uint160(uint256(hash)));
}

