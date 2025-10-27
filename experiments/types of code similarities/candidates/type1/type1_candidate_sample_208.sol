pragma solidity ^0.7.0;
abstract contract Proxy {
  function implementation() public view virtual returns (address impl);
  receive() payable external {
    _fallback();
  }
  fallback() payable external {
    _fallback();
  }
  function _fallback() private {
    address _impl = implementation();
    require(_impl != address(0));
    assembly {
      let ptr := mload(0x40)
      calldatacopy(ptr, 0, calldatasize())
      let result := delegatecall(gas(), _impl, ptr, calldatasize(), 0, 0)
      let size := returndatasize()
      returndatacopy(ptr, 0, size)
      switch result
      case 0 { revert(ptr, size) }
      default { return(ptr, size) }
    }
  }
}
contract UpgradeabilityProxy is Proxy {
  event Upgraded(address indexed implementation);
  bytes32 private constant implementationPosition = keccak256("org.zeppelinos.proxy.implementation");
  constructor() {}
  function implementation() public view override returns (address impl) {
    bytes32 position = implementationPosition;
    assembly {
      impl := sload(position)
    }
  }
  function setImplementation(address newImplementation) internal {
    bytes32 position = implementationPosition;
    assembly {
      sstore(position, newImplementation)
    }
  }
  function _upgradeTo(address newImplementation) internal {
    address currentImplementation = implementation();
    require(currentImplementation != newImplementation);
    setImplementation(newImplementation);
    emit Upgraded(newImplementation);
  }
}
contract OwnedUpgradabilityProxy is UpgradeabilityProxy {
  event ProxyOwnershipTransferred(address previousOwner, address newOwner);
  bytes32 private constant proxyOwnerPosition = keccak256("org.zeppelinos.proxy.owner");
  constructor() {
    setUpgradabilityOwner(msg.sender);
  }
  modifier onlyProxyOwner() {
    require(msg.sender == proxyOwner());
    _;
  }
  function proxyOwner() public view returns (address owner) {
    bytes32 position = proxyOwnerPosition;
    assembly {
      owner := sload(position)
    }
  }
  function setUpgradabilityOwner(address newProxyOwner) internal {
    bytes32 position = proxyOwnerPosition;
    assembly {
      sstore(position, newProxyOwner)
    }
  }
  function transferProxyOwnership(address newOwner) public onlyProxyOwner {
    require(newOwner != address(0));
    emit ProxyOwnershipTransferred(proxyOwner(), newOwner);
    setUpgradabilityOwner(newOwner);
  }
  function upgradeTo(address implementation) public onlyProxyOwner {
    _upgradeTo(implementation);
  }
  function upgradeToAndCall(address implementation, bytes memory data) payable public onlyProxyOwner {
    upgradeTo(implementation);
    (bool success, ) = address(this).call{value: msg.value}(data);
    require(success);
  }
}