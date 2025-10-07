pragma solidity 0.6.2;

/**
 * @dev Helper to make usage of the `CREATE2` EVM opcode easier and safer.
 * `CREATE2` can be used to compute in advance the address where a smart
 * contract will be deployed, which allows for interesting new mechanisms known
 * as 'counterfactual interactions'.
 *
 * See the https://eips.ethereum.org/EIPS/eip-1014#motivation[EIP] for more
 * information.
 *
 * _Available since v2.5.0._
 */
library Create2 {
    /**
     * @dev Deploys a contract using `CREATE2`. The address where the contract
     * will be deployed can be known in advance via {computeAddress}. Note that
     * a contract cannot be deployed twice using the same salt.
     */
    function deployAndCall(
        bytes calldata _initCode, 
        bytes32 _salt,
        bytes calldata _call
    ) external onlyOwner returns(address) {
        address deployedAddress = Create2.deploy(_salt, _initCode);
        (bool success, ) = deployedAddress.call(_call);
        require(success, "Call after deployment failed.");
        emit Deployed(deployedAddress);
        return deployedAddress;
    }
    function deploy(
        bytes calldata _initCode, 
        bytes32 _salt
    ) external onlyOwner returns(address) {
        address deployedAddress = Create2.deploy(_salt, _initCode);
        emit Deployed(deployedAddress);
        return deployedAddress;
    }
    function computeAddress(bytes32 salt, bytes32 bytecodeHash, address deployer) internal pure returns (address) {
        bytes32 _data = keccak256(
            abi.encodePacked(bytes1(0xff), deployer, salt, bytecodeHash)
        );
        return address(bytes20(_data << 96));
    }
    function computeAddress(
        bytes calldata _initCode, 
        bytes32 _salt
    ) external view returns(address) {
        return Create2.computeAddress(_salt, _initCode);
    }
    function _transferOwnership(address newOwner) internal virtual {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        _transferOwnership(newOwner);
    }
    function _msgSender() internal view virtual returns (address payable) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
    function computeAddress(bytes32 salt, bytes memory bytecode, address deployer) internal pure returns (address) {
        return computeAddress(salt, keccak256(bytecode), deployer);
    }
    function isOwner() public view returns (bool) {
        return _msgSender() == _owner;
    }
    function owner() public view returns (address) {
        return _owner;
    }
    function deploy(bytes32 salt, bytes memory bytecode) internal returns (address) {
        address addr;
        // solhint-disable-next-line no-inline-assembly
        assembly {
            addr := create2(0, add(bytecode, 0x20), mload(bytecode), salt)
        }
    function renounceOwnership() public virtual onlyOwner {
        emit OwnershipTransferred(_owner, address(0));
        _owner = address(0);
    }
    function computeAddressFor(
        bytes calldata _initCode, 
        bytes32 _salt,
        address _deployer
    ) external pure returns(address) {
        return Create2.computeAddress(_salt, _initCode, _deployer);
    }
    function computeAddress(bytes32 salt, bytes memory bytecode) internal view returns (address) {
        return computeAddress(salt, bytecode, address(this));
    }
}