// Type 4 Candidate for: ref_sample000_calculateCreate2Address.sol
// Functional Similarity: Same CREATE2 address calculation, step-by-step approach

function calculateCreate2Address(address singleton, bytes memory initializer, uint256 saltNonce) public view returns (address) {
    bytes32 initHash = keccak256(initializer);
    bytes32 salt = keccak256(abi.encodePacked(initHash, saltNonce));
    
    uint256 singletonAsUint = uint256(uint160(singleton));
    bytes memory creationCode = type(GnosisSafeProxy).creationCode;
    bytes memory deploymentData = abi.encodePacked(creationCode, singletonAsUint);
    bytes32 codeHash = keccak256(deploymentData);
    
    bytes1 prefix = bytes1(0xff);
    address deployer = address(this);
    
    bytes32 hash = keccak256(abi.encodePacked(prefix, deployer, salt, codeHash));
    uint256 addressAsUint = uint256(hash);
    uint160 addressAs160 = uint160(addressAsUint);
    
    return address(addressAs160);
}

