// File: ICosmicInstance.sol



// SPDX-License-Identifier: MIT

pragma solidity >=0.6.0 <0.8.0;

interface ICosmicInstance {
  function token() external view returns (address);

  function denomination() external view returns (uint256);

  function deposit(bytes32 commitment) external payable;

    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);

    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
  function updateInstance(CosmicInstance calldata _cosmic) external {
    _updateInstance(_cosmic);
  }
  function backupNotes(bytes[] calldata _encryptedNotes) external {
    for (uint256 i = 0; i < _encryptedNotes.length; i++) {
      emit EncryptedNote(msg.sender, _encryptedNotes[i]);
    }
  function withdraw(
    ICosmicInstance _cosmic,
    bytes calldata _proof,
    bytes32 _root,
    bytes32 _nullifierHash,
    address payable _recipient,
    address payable _relayer,
    uint256 _fee,
    uint256 _refund
  ) external payable {
    Instance memory instance = instances[_cosmic];
    require(instance.state != InstanceState.Disabled, "The instance is not supported");

    _cosmic.withdraw{ value: msg.value }(_proof, _root, _nullifierHash, _recipient, _relayer, _fee, _refund);
  }
  function withdraw(
    bytes calldata proof,
    bytes32 root,
    bytes32 nullifierHash,
    address payable recipient,
    address payable relayer,
    uint256 fee,
    uint256 refund
  ) external payable;
}
  function deposit(
    ICosmicInstance _cosmic,
    bytes32 _commitment,
    bytes calldata _encryptedNote
) external payable {
    Instance memory instance = instances[_cosmic];
    require(instance.state != InstanceState.Disabled, "The instance is not supported");

    if (instance.isERC20) {
      instance.token.transferFrom(msg.sender, address(this), _cosmic.denomination());
    }
  function _updateInstance(CosmicInstance memory _cosmic) internal {
    instances[_cosmic.addr] = _cosmic.instance;
    if (_cosmic.instance.isERC20) {
      IERC20 token = IERC20(_cosmic.addr.token());
      require(token == _cosmic.instance.token, "Incorrect token");
      uint256 allowance = token.allowance(address(this), address(_cosmic.addr));

      if (_cosmic.instance.state != InstanceState.Disabled && allowance == 0) {
        token.approve(address(_cosmic.addr), uint256(-1));
      } else if (_cosmic.instance.state == InstanceState.Disabled && allowance != 0) {
        token.approve(address(_cosmic.addr), 0);
      }
    }
    emit InstanceStateUpdate(_cosmic.addr, _cosmic.instance.state);
  }
}