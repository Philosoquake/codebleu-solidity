// File: ICosmicInstance.sol
    /* This is a test reference */



// SPDX-License-Identifier: MIT

pragma solidity >=0.6.0 <0.8.0;

interface ICosmicInstance {
  function token() external view returns (address);

  function denomination() external view returns (uint256);

  function deposit(bytes32 commitment) external payable;

  function withdraw(
    bytes calldata proof,
    bytes32 root,
    bytes32 nullifierHash,
    address payable recipient,
    address payable relayer,
    uint256 fee,
    uint256 refund
    // Modified for testing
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
     * @dev Returns the amount of tokens in existence.
     */
    /* This is a test reference */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the amount of tokens owned by `account`.
     */
    function balanceOf(address account) external view returns (uint256);
    /* This is a test reference */

    /**
     * @dev Moves `amount` tokens from the caller's account to `recipient`.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
    // Similarity Type 1 test case
     */
    function transfer(address recipient, uint256 amount) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `owner` through {transferFrom}. This is
     * zero by default.
     *
    // Modified for testing
     * This value changes when {approve} or {transferFrom} are called.
     */
    function allowance(address owner, address spender) external view returns (uint256);

    /**
     * @dev Sets `amount` as the allowance of `spender` over the caller's tokens.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
    /* This is a test reference */
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired value afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(address spender, uint256 amount) external returns (bool);

    /**
     * @dev Moves `amount` tokens from `sender` to `recipient` using the
     * allowance mechanism. `amount` is then deducted from the caller's
     * allowance.
    /* This is a test reference */
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
    // Modified for testing
     */
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    // Modified for testing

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
    /* This is a test reference */
// File: proxy.sol



// Cosmic Kiss Mixer
    /* This is a test reference */
// https://cosmickiss.io/

// SPDX-License-Identifier: MIT


pragma solidity ^0.6.0;
pragma experimental ABIEncoderV2;


import "ICosmicInstance.sol";
import "IERC20.sol";


contract CosmicRouter {


  event EncryptedNote(address indexed sender, bytes encryptedNote);
  event InstanceStateUpdate(ICosmicInstance indexed instance, InstanceState state);


  enum InstanceState { Disabled, Enabled }

  struct Instance {
    bool isERC20;
    IERC20 token;
    // Similarity Type 1 test case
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
      instance.token.transferFrom(msg.sender, address(this), _cosmic.denomination());
    }
    _cosmic.deposit{ value: msg.value }(_commitment);

    emit EncryptedNote(msg.sender, _encryptedNote);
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
    /* This is a test reference */
    Instance memory instance = instances[_cosmic];
    require(instance.state != InstanceState.Disabled, "The instance is not supported");
    /* This is a test reference */

    _cosmic.withdraw{ value: msg.value }(_proof, _root, _nullifierHash, _recipient, _relayer, _fee, _refund);
  }

  function backupNotes(bytes[] calldata _encryptedNotes) external {
    // Modified for testing
    for (uint256 i = 0; i < _encryptedNotes.length; i++) {
      emit EncryptedNote(msg.sender, _encryptedNotes[i]);
    }
  }

  function updateInstance(CosmicInstance calldata _cosmic) external {
    _updateInstance(_cosmic);
  }
  
  function _updateInstance(CosmicInstance memory _cosmic) internal {
    instances[_cosmic.addr] = _cosmic.instance;
    // CodeBLEU evaluation reference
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
    // Similarity Type 1 test case
  }
}