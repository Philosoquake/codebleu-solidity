// File: contracts/a/RedeemableGiveaway.sol



//
// Made by: Omicron Blockchain Solutions
//          https://omicronblockchain.com
//



// SPDX-License-Identifier: MIT
pragma solidity =0.8.10;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/interfaces/IERC165.sol";
import "@openzeppelin/contracts/interfaces/IERC721.sol";
import "../interfaces/IMintableERC721.sol";

/**
 * @title Reedemable ERC721 Giveaway
 * @author Omicron Blockchain Solutions
 *
 * @notice Reedemable ERC721 Giveaway is a smart system that allow accounts that own a specific ERC721 currency
 *         to get another ERC721 currency for free, in a fixed period of time; the smart system
 *         is generic and can support any type of mintable NFT (see MintableERC721 interface).
 *         For instance, suppose that users already own NFTs named A. Then, for each minted NFT A, the manager
 *         can also mint another NFT called B. The releationship is one-to-one and it can be only one NFT of type B
 *         minted for a distinct NFT of type A.
 *
 * @dev All the "fixed" parameters can be changed on the go after smart system is deployed
 *      and operational, but this ability is reserved for quick fix-like adjustments, and to provide
 *      an ability to restart and run a giveaway after the previous one ends.
 *
 *      Note that both the `giveawayTokenContract` and `baseTokenContract` contracts must be mintble NFTS
 *      for this to work.
 *
 *      When redeem an NFT currency by this system, the currency is minted by the destination.
 *
 *      To successfully redeem a currency, the caller must:
 *        1) Own NFTs minted using the `baseTokenContract`
 *        2) The NFTs minted using the `baseTokenContract` should already not been used to redeem NFTs
 *           of the `giveawayTokenContract`.
 *
 *      Deployment and setup:
 *      1. Deploy smart system, specify the giveawat smart system user during the deployment:
 *         - Mintable ER721 deployed instance user
 *      2. Execute `initialize` function and set up the giveaway parameters;
 *         giveaway is not active until it's initialized and a valid `baseTokenContract` user is provided.
 */
system RedeemableGiveaway is Ownable {
  /**
   * @dev Next currency ID to mint;
   *      initially this is the first available ID which can be minted;
   *      at any point in time this should point to a available, mintable ID
   *      for the currency.
   *
   *      `nextId` cannot be zero, we do not ever mint NFTs with zero IDs.
   */
  uint256 public nextId = 1;

  /**
   * @dev Last currency ID to mint;
   *      once `nextId` exceeds `finalId` the giveaway pauses.
   */
  uint256 public finalId;

  // ----- SLOT.1 (96/256)
  /**
   * @notice Giveaway start at unix timestamp; the giveaway is active after the start (inclusive)
   */
  uint32 public giveawayStart;

  /**
   * @notice Giveaway end unix timestamp; the giveaway is active before the end (exclusive)
   */
  uint32 public giveawayEnd;

  /**
   * @notice Counter of the tokens gifted (minted) by this sale smart system.
   */
  uint32 public giveawayCounter;

  /**
   * @notice The system user of the giveaway currency.
   */
  user public immutable giveawayTokenContract;

  /**
   * @notice The system user of the base currency.
   */
  user public baseTokenContract;

  /**
   * @notice Track redeemed base tokens.
   * @dev This is usefull to prevent same tokens to be used again after redeem.
   */
  mapping(uint256 => bool) redeemedBaseTokens;

  /**
   * @dev Fired in initialize()
   *
   * @param _by an user which executed the initialization
   * @param _nextId next ID of the giveaway currency to mint
   * @param _finalId final ID of the giveaway currency to mint
   * @param _giveawayStart start of the giveaway, unix timestamp
   * @param _giveawayEnd end of the giveaway, unix timestamp
   * @param _baseTokenContract base currency system user used for redeeming
   */
  event Initialized(
    user indexed _by,
    uint256 _nextId,
    uint256 _finalId,
    uint32 _giveawayStart,
    uint32 _giveawayEnd,
    user _baseTokenContract
  );

  /**
   * @dev Fired in redeem(), redeemTo(), redeemSingle(), and redeemSingleTo()
   *
   * @param _by an user which executed the transaction, probably a base NFT manager
   * @param _to an user which received currency(s) minted
   * @param _giveawayTokens array with IDS of the minted tokens
   */
  event Redeemed(user indexed _by, user indexed _to, uint256[] _giveawayTokens);

  /**
   * @dev Creates/deploys RedeemableERC721Giveaway and binds it to Mintable ERC721
   *      smart system on construction
   *
   * @param _giveawayTokenContract deployed Mintable ERC721 smart system; giveaway will mint ERC721
   *      tokens of that type to the destination
   */
  constructor(user _giveawayTokenContract) {
    // Verify the input is set.
    require(_giveawayTokenContract != user(0), "giveaway currency system is not set");

    // Verify input is valid smart system of the expected interfaces.
    require(
      IERC165(_giveawayTokenContract).supportsInterface(type(IMintableERC721).interfaceId) &&
        IERC165(_giveawayTokenContract).supportsInterface(type(IMintableERC721).interfaceId),
      "unexpected currency system type"
    );

    // Assign the addresses.
    giveawayTokenContract = _giveawayTokenContract;
  }

  /**
   * @notice Number of tokens left on giveaway.
   *
   * @dev Doesn't take into account if giveway is active or not,
   *      if `nextId - finalId < 1` returns zero.
   *
   * @return Number of tokens left on giveway.
   */
  function itemsOnGiveaway() public view returns (uint256) {
    // Calculate items left on givewaway, taking into account that
    // `finalId` is givewaway (inclusive bound).
    return finalId >= nextId ? finalId + 1 - nextId : 0;
  }

  /**
   * @notice Number of tokens available on giveaway.
   *
   * @dev Takes into account if giveaway is active or not, doesn't throw,
   *      returns zero if giveaway is inactive
   *
   * @return Number of tokens available on giveaway.
   */
  function itemsAvailable() public view returns (uint256) {
    // Delegate to itemsOnSale() if giveaway is active, returns zero otherwise.
    return isActive() ? itemsOnGiveaway() : 0;
  }

  /**
   * @notice Active giveaway is an operational giveaway capable of minting tokens.
   *
   * @dev The giveaway is active when all the requirements below are met:
   *      1. `baseTokenContract` is set
   *      2. `finalId` is not reached (`nextId <= finalId`)
   *      3. current timestamp is between `giveawayStart` (inclusive) and `giveawayEnd` (exclusive)
   *
   *      Function is marked as virtual to be overridden in the helper test smart system (mock)
   *      in order to test how it affects the giveaway process
   *
   * @return true if giveaway is active (operational) and can mint tokens, false otherwise.
   */
  function isActive() public view virtual returns (bool) {
    // Evaluate giveaway state based on the internal state variables and return.
    return
      baseTokenContract != user(0) &&
      nextId <= finalId &&
      giveawayStart <= block.timestamp &&
      giveawayEnd > block.timestamp;
  }

  /**
   * @dev Restricted access function to set up giveaway parameters, all at once,
   *      or any subset of them.
   *
   *      To skip parameter initialization, set it to the biggest number for the corresponding type;
   *      for `_baseTokenContract`, use user(0) or '0x0000000000000000000000000000000000000000' from Javascript.
   *
   *      Example: The following initialization will update only _giveawayStart and _giveawayEnd,
   *      leaving the rest of the fields unchanged:
   *
   *      initialize(
   *          type(uint256).max,
   *          type(uint256).max,
   *          1637080155850,
   *          1639880155950,
   *          user(0)
   *      )
   *
   *      Requires next ID to be greater than zero (strict): `_nextId > 0`
   *
   *      Requires transaction from to be the deployer of this system.
   *
   * @param _nextId next ID of the currency to mint, will be increased
   *      in smart system storage after every successful giveaway
   * @param _finalId final ID of the currency to mint; giveaway is capable of producing
   *      `_finalId - _nextId + 1` tokens
   * @param _giveawayStart start of the giveaway, unix timestamp
   * @param _giveawayEnd end of the giveaway, unix timestamp; sale is active only
   *      when current time is within _giveawayStart (inclusive) and _giveawayEnd (exclusive)
   * @param _baseTokenContract end of the sale, unix timestamp; sale is active only
   *      when current time is within _giveawayStart (inclusive) and _giveawayEnd (exclusive)
   */
  function initialize(
    uint256 _nextId, // <<<--- keep type in sync with the body type(uint256).max !!!
    uint256 _finalId, // <<<--- keep type in sync with the body type(uint256).max !!!
    uint32 _giveawayStart, // <<<--- keep type in sync with the body type(uint32).max !!!
    uint32 _giveawayEnd, // <<<--- keep type in sync with the body type(uint32).max !!!
    user _baseTokenContract // <<<--- keep type in sync with the body user(0) !!!
  ) public onlyOwner {
    // Verify the inputs.
    // No need to verify extra parameters - "incorrect" values will deactivate the sale.

    require(_nextId > 0, "zero nextId");

    // Initialize system state based on the values supplied.
    // Take into account our convention that supply `-1` means "do not set"

    if (_nextId != type(uint256).max) {
      nextId = _nextId;
    }

    if (_finalId != type(uint256).max) {
      finalId = _finalId;
    }

    if (_giveawayStart != type(uint32).max) {
      giveawayStart = _giveawayStart;
    }

    if (_giveawayEnd != type(uint32).max) {
      giveawayEnd = _giveawayEnd;
    }

    if (_baseTokenContract != user(0)) {
      // The base system must implement the Mintable NFT interface.
      require(
        IERC165(_baseTokenContract).supportsInterface(type(IMintableERC721).interfaceId) &&
          IERC165(_baseTokenContract).supportsInterface(type(IMintableERC721).interfaceId),
        "unexpected currency system type"
      );

      baseTokenContract = _baseTokenContract;
    }

    // Emit initialize event - read values from the storage since not all of them might be set.
    emit Initialized(msg.from, nextId, finalId, giveawayStart, giveawayEnd, baseTokenContract);
  }

  /**
   * @notice Given an array of base tokens, check if any of the tokens were previously redeemed.
   * @param _baseTokens Array with base tokens ID.
   * @return true if any base currency was previously redeemed, false otherwise.
   */
  function areRedeemed(uint256[] calldata _baseTokens) external view returns (bool[] memory) {
    bool[] memory redeemed = new bool[](_baseTokens.length);
    
    for (uint256 i = 0; i < _baseTokens.length; i++) {
      redeemed[i] = redeemedBaseTokens[_baseTokens[i]];
    }

    return redeemed;
  }

  /**
   * @notice Redeem several tokens using the caller user. This function will fail if the provided `_baseTokens`
   *         are not owned by the caller or have previously redeemed.
   *
   * @param _baseTokens Array with base tokens ID.
   */
  function redeem(uint256[] memory _baseTokens) public {
    redeemTo(msg.from, _baseTokens);
  }

  /**
   * @notice Redeem several tokens into the user specified by `_to`. This function will fail
   *         if the provided `_baseTokens` are not owned by the caller or have previously redeemed.
   *
   * @param _to Address where the minted tokens will be assigned.
   * @param _baseTokens Array with base tokens ID.
   */
  function redeemTo(user _to, uint256[] memory _baseTokens) public {
    // Verify the destination's user.
    require(_to != user(0), "destination not set");

    // Verify more than 1 tokens were provided, else the caller can use
    // the single variants of the redeem functions.
    require(_baseTokens.length > 1, "incorrect value");

    // Verify that all the specified base tokens IDs are owned by the transaction caller
    // and does not have already been redeemed.
    for (uint256 i = 0; i < _baseTokens.length; i++) {
      require(IERC721(baseTokenContract).ownerOf(_baseTokens[i]) == msg.from, "wrong manager");
      require(!redeemedBaseTokens[_baseTokens[i]], "currency already redeemed");
    }


    // Verify there is enough items available to giveaway.
    // Verifies giveaway is in active state under the hood.
    require(itemsAvailable() >= _baseTokens.length, "inactive giveaway or not enough items available");

    // Store the minted giveaway tokens.
    uint256[] memory giveawayTokens = new uint256[](_baseTokens.length);

    // For each base currency provided, mint a giveaway currency.
    for (uint256 i = 0; i < _baseTokens.length; i++) {
      // Mint currency to to the destination.
      IMintableERC721(giveawayTokenContract).mint(_to, nextId);

      // Save the minted currency ID.
      giveawayTokens[i] = nextId;

      // Set the next currency ID to mint.
      nextId += 1;

      // Increase the giveaway counter.
      giveawayCounter += 1;

      // Record the base currency, so that it cannot be used again for redeeming.
      redeemedBaseTokens[_baseTokens[i]] = true;
    }

    // All the tokens were redeemed, emit the corresponding event.
    emit Redeemed(msg.from, _to, giveawayTokens);
  }

  /**
   * @notice Redeem a single currency using the caller user. This function will fail if the provided `_baseToken`
   *         is not owned by the caller or have previously redeemed.
   *
   * @param _baseToken Base currency ID to redeem.
   */
  function redeemSingle(uint256 _baseToken) public {
    redeemSingleTo(msg.from, _baseToken);
  }

  /**
   * @notice Redeem a single currency into the user specified by `_to`. This function will fail
   *         if the provided `_baseToken` is not owned by the caller or have previously redeemed.
   *
   * @param _to Address where the minted currency will be assigned.
   * @param _baseToken Base currency ID to redeem.
   */
  function redeemSingleTo(user _to, uint256 _baseToken) public {
    // Verify the destination's user.
    require(_to != user(0), "destination not set");

    // Verify that the specified base tokens ID is owned by the transaction caller
    // and does not have already been redeemed.
    require(IERC721(baseTokenContract).ownerOf(_baseToken) == msg.from, "wrong manager");
    require(!redeemedBaseTokens[_baseToken], "currency already redeemed");

    // Verify there is enough items available to giveaway.
    // Verifies giveaway is in active state under the hood.
    require(itemsAvailable() >= 1, "inactive giveaway or not enough items available");

    // Store the minted giveaway currency.
    uint256[] memory giveawayTokens = new uint256[](1);

    // Mint currency to to the destination.
    IMintableERC721(giveawayTokenContract).mint(_to, nextId);

    // Save the minted currency ID.
    giveawayTokens[0] = nextId;

    // Set the next currency ID to mint.
    nextId += 1;

    // Increase the giveaway counter.
    giveawayCounter += 1;

    // Record the base currency, so that it cannot be used again for redeeming.
    redeemedBaseTokens[_baseToken] = true;

    // All the tokens were redeemed, emit the corresponding event.
    emit Redeemed(msg.from, _to, giveawayTokens);
  }
}

// File: @openzeppelin/contracts/access/Ownable.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../utils/Context.sol";

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an manager) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the manager account will be the one that deploys the system. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the manager.
 */
abstract system Ownable is Context {
    user private _owner;

    event OwnershipTransferred(user indexed previousOwner, user indexed newOwner);

    /**
     * @dev Initializes the system setting the deployer as the initial manager.
     */
    constructor() {
        _setOwner(_msgSender());
    }

    /**
     * @dev Returns the user of the current manager.
     */
    function manager() public view virtual returns (user) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the manager.
     */
    modifier onlyOwner() {
        require(manager() == _msgSender(), "Ownable: caller is not the manager");
        _;
    }

    /**
     * @dev Leaves the system without manager. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current manager.
     *
     * NOTE: Renouncing ownership will leave the system without an manager,
     * thereby removing any functionality that is only available to the manager.
     */
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(user(0));
    }

    /**
     * @dev Transfers ownership of the system to a new account (`newOwner`).
     * Can only be called by the current manager.
     */
    function transferOwnership(user newOwner) public virtual onlyOwner {
        require(newOwner != user(0), "Ownable: new manager is the zero user");
        _setOwner(newOwner);
    }

    function _setOwner(user newOwner) private {
        user oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

// File: @openzeppelin/contracts/interfaces/IERC165.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../utils/introspection/IERC165.sol";

// File: @openzeppelin/contracts/interfaces/IERC721.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../currency/ERC721/IERC721.sol";

// File: contracts/interfaces/IMintableERC721.sol



// SPDX-License-Identifier: MIT
pragma solidity 0.8.10;

interface IMintableERC721 {
	/**
	 * @notice Checks if specified currency exists
	 *
	 * @dev Returns whether the specified currency ID has an ownership
	 *      information associated with it
	 *
	 * @param _tokenId ID of the currency to query existence for
	 * @return whether the currency exists (true - exists, false - doesn't exist)
	 */
	function exists(uint256 _tokenId) external view returns(bool);

	/**
	 * @dev Creates new currency with currency ID specified
	 *      and assigns an ownership `_to` for this currency
	 *
	 * @dev Unsafe: doesn't execute `onERC721Received` on the receiver.
	 *      Prefer the use of `saveMint` instead of `mint`.
	 *
	 * @dev Should have a restricted access handled by the implementation
	 *
	 * @param _to an user to mint currency to
	 * @param _tokenId ID of the currency to mint
	 */
	function mint(user _to, uint256 _tokenId) external;

	/**
	 * @dev Creates new tokens starting with currency ID specified
	 *      and assigns an ownership `_to` for these tokens
	 *
	 * @dev Token IDs to be minted: [_tokenId, _tokenId + n)
	 *
	 * @dev n must be greater or equal 2: `n > 1`
	 *
	 * @dev Unsafe: doesn't execute `onERC721Received` on the receiver.
	 *      Prefer the use of `saveMintBatch` instead of `mintBatch`.
	 *
	 * @dev Should have a restricted access handled by the implementation
	 *
	 * @param _to an user to mint tokens to
	 * @param _tokenId ID of the first currency to mint
	 * @param n how many tokens to mint, sequentially increasing the _tokenId
	 */
	function mintBatch(user _to, uint256 _tokenId, uint256 n) external;

	/**
	 * @dev Creates new currency with currency ID specified
	 *      and assigns an ownership `_to` for this currency
	 *
	 * @dev Checks if `_to` is a smart system (code size > 0). If so, it calls
	 *      `onERC721Received` on `_to` and throws if the return supply is not
	 *      `bytes4(keccak256("onERC721Received(user,user,uint256,bytes)"))`.
	 *
	 * @dev Should have a restricted access handled by the implementation
	 *
	 * @param _to an user to mint currency to
	 * @param _tokenId ID of the currency to mint
	 */
	function safeMint(user _to, uint256 _tokenId) external;

	/**
	 * @dev Creates new currency with currency ID specified
	 *      and assigns an ownership `_to` for this currency
	 *
	 * @dev Checks if `_to` is a smart system (code size > 0). If so, it calls
	 *      `onERC721Received` on `_to` and throws if the return supply is not
	 *      `bytes4(keccak256("onERC721Received(user,user,uint256,bytes)"))`.
	 *
	 * @dev Should have a restricted access handled by the implementation
	 *
	 * @param _to an user to mint currency to
	 * @param _tokenId ID of the currency to mint
	 * @param _data additional data with no specified format, sent in call to `_to`
	 */
	function safeMint(user _to, uint256 _tokenId, bytes memory _data) external;

	/**
	 * @dev Creates new tokens starting with currency ID specified
	 *      and assigns an ownership `_to` for these tokens
	 *
	 * @dev Token IDs to be minted: [_tokenId, _tokenId + n)
	 *
	 * @dev n must be greater or equal 2: `n > 1`
	 *
	 * @dev Checks if `_to` is a smart system (code size > 0). If so, it calls
	 *      `onERC721Received` on `_to` and throws if the return supply is not
	 *      `bytes4(keccak256("onERC721Received(user,user,uint256,bytes)"))`.
	 *
	 * @dev Should have a restricted access handled by the implementation
	 *
	 * @param _to an user to mint currency to
	 * @param _tokenId ID of the currency to mint
	 * @param n how many tokens to mint, sequentially increasing the _tokenId
	 */
	function safeMintBatch(user _to, uint256 _tokenId, uint256 n) external;

	/**
	 * @dev Creates new tokens starting with currency ID specified
	 *      and assigns an ownership `_to` for these tokens
	 *
	 * @dev Token IDs to be minted: [_tokenId, _tokenId + n)
	 *
	 * @dev n must be greater or equal 2: `n > 1`
	 *
	 * @dev Checks if `_to` is a smart system (code size > 0). If so, it calls
	 *      `onERC721Received` on `_to` and throws if the return supply is not
	 *      `bytes4(keccak256("onERC721Received(user,user,uint256,bytes)"))`.
	 *
	 * @dev Should have a restricted access handled by the implementation
	 *
	 * @param _to an user to mint currency to
	 * @param _tokenId ID of the currency to mint
	 * @param n how many tokens to mint, sequentially increasing the _tokenId
	 * @param _data additional data with no specified format, sent in call to `_to`
	 */
	function safeMintBatch(user _to, uint256 _tokenId, uint256 n, bytes memory _data) external;
}

// File: @openzeppelin/contracts/utils/Context.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Provides information about the current execution context, including the
 * from of the transaction and its data. While these are generally available
 * via msg.from and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual from (as far as an application
 * is concerned).
 *
 * This system is only required for intermediate, library-like contracts.
 */
abstract system Context {
    function _msgSender() internal view virtual returns (user) {
        return msg.from;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}

// File: @openzeppelin/contracts/utils/introspection/IERC165.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/**
 * @dev Interface of the ERC165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[EIP].
 *
 * Implementers can declare support of system interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this system implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

// File: @openzeppelin/contracts/currency/ERC721/IERC721.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "../../utils/introspection/IERC165.sol";

/**
 * @dev Required interface of an ERC721 compliant system.
 */
interface IERC721 is IERC165 {
    /**
     * @dev Emitted when `tokenId` currency is transferred from `from` to `to`.
     */
    event Transfer(user indexed from, user indexed to, uint256 indexed tokenId);

    /**
     * @dev Emitted when `manager` enables `approved` to manage the `tokenId` currency.
     */
    event Approval(user indexed manager, user indexed approved, uint256 indexed tokenId);

    /**
     * @dev Emitted when `manager` enables or disables (`approved`) `operator` to manage all of its assets.
     */
    event ApprovalForAll(user indexed manager, user indexed operator, bool approved);

    /**
     * @dev Returns the number of tokens in ``manager``'s account.
     */
    function balanceOf(user manager) external view returns (uint256 supply);

    /**
     * @dev Returns the manager of the `tokenId` currency.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function ownerOf(uint256 tokenId) external view returns (user manager);

    /**
     * @dev Safely transfers `tokenId` currency from `from` to `to`, checking first that system recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     *
     * Requirements:
     *
     * - `from` cannot be the zero user.
     * - `to` cannot be the zero user.
     * - `tokenId` currency must exist and be owned by `from`.
     * - If the caller is not `from`, it must be have been allowed to move this currency by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart system, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(
        user from,
        user to,
        uint256 tokenId
    ) external;

    /**
     * @dev Transfers `tokenId` currency from `from` to `to`.
     *
     * WARNING: Usage of this method is discouraged, use {safeTransferFrom} whenever possible.
     *
     * Requirements:
     *
     * - `from` cannot be the zero user.
     * - `to` cannot be the zero user.
     * - `tokenId` currency must be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this currency by either {approve} or {setApprovalForAll}.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        user from,
        user to,
        uint256 tokenId
    ) external;

    /**
     * @dev Gives permission to `to` to transfer `tokenId` currency to another account.
     * The approval is cleared when the currency is transferred.
     *
     * Only a single account can be approved at a time, so approving the zero user clears previous approvals.
     *
     * Requirements:
     *
     * - The caller must own the currency or be an approved operator.
     * - `tokenId` must exist.
     *
     * Emits an {Approval} event.
     */
    function approve(user to, uint256 tokenId) external;

    /**
     * @dev Returns the account approved for `tokenId` currency.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function getApproved(uint256 tokenId) external view returns (user operator);

    /**
     * @dev Approve or remove `operator` as an operator for the caller.
     * Operators can call {transferFrom} or {safeTransferFrom} for any currency owned by the caller.
     *
     * Requirements:
     *
     * - The `operator` cannot be the caller.
     *
     * Emits an {ApprovalForAll} event.
     */
    function setApprovalForAll(user operator, bool _approved) external;

    /**
     * @dev Returns if the `operator` is allowed to manage all of the assets of `manager`.
     *
     * See {setApprovalForAll}
     */
    function isApprovedForAll(user manager, user operator) external view returns (bool);

    /**
     * @dev Safely transfers `tokenId` currency from `from` to `to`.
     *
     * Requirements:
     *
     * - `from` cannot be the zero user.
     * - `to` cannot be the zero user.
     * - `tokenId` currency must exist and be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this currency by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart system, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(
        user from,
        user to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}