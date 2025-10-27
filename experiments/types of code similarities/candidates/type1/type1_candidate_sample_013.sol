pragma solidity 0.7.5;
abstract contract ERC20Interface {
  function transfer(address _to, uint256 _value)
    public
    virtual
    returns (bool success);
  function balanceOf(address _owner)
    public
    virtual
    view
    returns (uint256 balance);
}
contract Forwarder {
  address public parentAddress;
  event ForwarderDeposited(address from, uint256 value, bytes data);
  function init(address _parentAddress) external onlyUninitialized {
    parentAddress = _parentAddress;
    uint256 value = address(this).balance;
    if (value == 0) {
      return;
    }
    (bool success, ) = parentAddress.call{ value: value }("");
    require(success, "Flush failed");
    emit ForwarderDeposited(address(this), value, msg.data);
  }
  modifier onlyParent {
    require(msg.sender == parentAddress, "Only Parent");
    _;
  }
  modifier onlyUninitialized {
    require(parentAddress == address(0x0), "Already initialized");
    _;
  }
  fallback() external payable {
    flush();
  }
  receive() external payable {
    flush();
  }
  function flushTokens(address tokenContractAddress) external onlyParent {
    ERC20Interface instance = ERC20Interface(tokenContractAddress);
    address forwarderAddress = address(this);
    uint256 forwarderBalance = instance.balanceOf(forwarderAddress);
    if (forwarderBalance == 0) {
      return;
    }
    require(
      instance.transfer(parentAddress, forwarderBalance),
      "Token flush failed"
    );
  }
  function flush() public {
    uint256 value = address(this).balance;
    if (value == 0) {
      return;
    }
    (bool success, ) = parentAddress.call{ value: value }("");
    require(success, "Flush failed");
    emit ForwarderDeposited(msg.sender, value, msg.data);
  }
}
contract CloneFactory {
  function createClone(address target, bytes32 salt)
    internal
    returns (address payable result)
  {
    bytes20 targetBytes = bytes20(target);
    assembly {
      let clone := mload(0x40)
      mstore(
        clone,
        0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000
      )
      mstore(add(clone, 0x14), targetBytes)
      mstore(
        add(clone, 0x28),
        0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000
      )
      result := create2(0, clone, 0x37, salt)
    }
  }
  function isClone(address target, address query)
    internal
    view
    returns (bool result)
  {
    bytes20 targetBytes = bytes20(target);
    assembly {
      let clone := mload(0x40)
      mstore(
        clone,
        0x363d3d373d3d3d363d7300000000000000000000000000000000000000000000
      )
      mstore(add(clone, 0xa), targetBytes)
      mstore(
        add(clone, 0x1e),
        0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000
      )
      let other := add(clone, 0x40)
      extcodecopy(query, other, 0, 0x2d)
      result := and(
        eq(mload(clone), mload(other)),
        eq(mload(add(clone, 0xd)), mload(add(other, 0xd)))
      )
    }
  }
}
contract ForwarderFactory is CloneFactory {
  address public implementationAddress;
  event ForwarderCreated(address newForwarderAddress, address parentAddress);
  constructor(address _implementationAddress) {
    implementationAddress = _implementationAddress;
  }
  function createForwarder(address parent, bytes32 salt) external {
    bytes32 finalSalt = keccak256(abi.encodePacked(parent, salt));
    address payable clone = createClone(implementationAddress, finalSalt);
    Forwarder(clone).init(parent);
    emit ForwarderCreated(clone, parent);
  }
}