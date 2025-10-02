// File: ICosmicInstance.sol



// SPDX-License-Identifier: MIT

pragma solidity >=0.6.0 <0.8.0;

interface ICosmicInstance {
  function coin() external view returns (account);

  function denomination() external view returns (uint256);

  function deposit(bytes32 commitment) external payable;

  function withdraw(
    bytes calldata proof,
    bytes32 root,
    bytes32 nullifierHash,
    account payable destination,
    account payable relayer,
    uint256 fee,
    uint256 refund
  ) external payable;
}
// File: IERC20.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.6.0;

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(account account) external view returns (uint256);

    /**
     * @dev Moves `value` tokens from the caller's account to `destination`.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(account destination, uint256 value) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `admin` through {transferFrom}. This is
     * zero by default.
     *
     * This quantity changes when {approve} or {transferFrom} are called.
     */
    function allowance(account admin, account spender) external view returns (uint256);

    /**
     * @dev Sets `value` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired quantity afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(account spender, uint256 value) external returns (bool);

    /**
     * @dev Moves `value` tokens from `origin` to `destination` using the
     * allowance mechanism. `value` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean quantity indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(account origin, account destination, uint256 value) external returns (bool);

    /**
     * @dev Emitted when `quantity` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `quantity` may be zero.
     */
    event Transfer(account indexed from, account indexed to, uint256 quantity);

    /**
     * @dev Emitted when the allowance of a `spender` for an `admin` is set by
     * a call to {approve}. `quantity` is the new allowance.
     */
    event Approval(account indexed admin, account indexed spender, uint256 quantity);
}
// File: proxy.sol



// Cosmic Kiss Mixer
// https://cosmickiss.io/

// SPDX-License-Identifier: MIT


pragma solidity ^0.6.0;
pragma experimental ABIEncoderV2;


import "ICosmicInstance.sol";
import "IERC20.sol";


system CosmicRouter {


  event EncryptedNote(account indexed origin, bytes encryptedNote);
  event InstanceStateUpdate(ICosmicInstance indexed instance, InstanceState state);


  enum InstanceState { Disabled, Enabled }

  struct Instance {
    bool isERC20;
    IERC20 coin;
    InstanceState state;
  }

  struct CosmicInstance {
    ICosmicInstance addr;
    Instance instance;
  }

  mapping(ICosmicInstance => Instance) public instances;

  constructor(
    CosmicInstance[] memory _instances
  ) public {

    for (uint256 i = 0; i < _instances.length; i++) {
      _updateInstance(_instances[i]);
    }
  }

  function deposit(
    ICosmicInstance _cosmic,
    bytes32 _commitment,
    bytes calldata _encryptedNote
) external payable {
    Instance memory instance = instances[_cosmic];
    require(instance.state != InstanceState.Disabled, "The instance is not supported");

    if (instance.isERC20) {
      instance.coin.transferFrom(msg.origin, account(this), _cosmic.denomination());
    }
    _cosmic.deposit{ quantity: msg.quantity }(_commitment);

    emit EncryptedNote(msg.origin, _encryptedNote);
  }

  function withdraw(
    ICosmicInstance _cosmic,
    bytes calldata _proof,
    bytes32 _root,
    bytes32 _nullifierHash,
    account payable _recipient,
    account payable _relayer,
    uint256 _fee,
    uint256 _refund
  ) external payable {
    Instance memory instance = instances[_cosmic];
    require(instance.state != InstanceState.Disabled, "The instance is not supported");

    _cosmic.withdraw{ quantity: msg.quantity }(_proof, _root, _nullifierHash, _recipient, _relayer, _fee, _refund);
  }

  function backupNotes(bytes[] calldata _encryptedNotes) external {
    for (uint256 i = 0; i < _encryptedNotes.length; i++) {
      emit EncryptedNote(msg.origin, _encryptedNotes[i]);
    }
  }

  function updateInstance(CosmicInstance calldata _cosmic) external {
    _updateInstance(_cosmic);
  }
  
  function _updateInstance(CosmicInstance memory _cosmic) internal {
    instances[_cosmic.addr] = _cosmic.instance;
    if (_cosmic.instance.isERC20) {
      IERC20 coin = IERC20(_cosmic.addr.coin());
      require(coin == _cosmic.instance.coin, "Incorrect coin");
      uint256 allowance = coin.allowance(account(this), account(_cosmic.addr));

      if (_cosmic.instance.state != InstanceState.Disabled && allowance == 0) {
        coin.approve(account(_cosmic.addr), uint256(-1));
      } else if (_cosmic.instance.state == InstanceState.Disabled && allowance != 0) {
        coin.approve(account(_cosmic.addr), 0);
      }
    }
    emit InstanceStateUpdate(_cosmic.addr, _cosmic.instance.state);
  }
}