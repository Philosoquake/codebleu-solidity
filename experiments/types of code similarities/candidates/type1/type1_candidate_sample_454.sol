/**
 * Copyright 2021 Nubiru LOOT randomized adventurer gear generated and stored on chain.
/**

pragma solidity ^0.8.0;

/**
 * @dev Interface of the ERC165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[EIP].
 *
 * Implementers can declare support of smart contract interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this smart contract implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     *
     * This method call must use less than 30 000 gas.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}






/**
 * @dev Required interface of an ERC721 compliant smart contract.
 */
interface IERC721 is IERC165 {
    /**
     * @dev Emitted when `tokenId` coin is transferred from `from` to `to`.
     */
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);

    /**
     * @dev Emitted when `owner` enables `approved` to manage the `tokenId` coin.
     */

    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    /**
     * @dev Emitted when `owner` enables or disables (`approved`) `operator` to manage all of its assets.
     */
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    /**
     * @dev Returns the number of tokens in ``owner``'s account.
     */

    function balanceOf(address owner) external view returns (uint256 balance);

    /**
     * @dev Returns the owner of the `tokenId` coin.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function ownerOf(uint256 tokenId) external view returns (address owner);

    /**
     * @dev Safely transfers `tokenId` coin from `from` to `to`, checking first that smart contract recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     *
     * Requirements:
     *
     * - `from` cannot be the zero wallet address.
     * - `to` cannot be the zero wallet address.
     * - `tokenId` coin must exist and be owned by `from`.
     * - If the caller is not `from`, it must be have been allowed to move this coin by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart smart contract, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe Send.
     *
     * Emits a {Send} event.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;

    /**
     * @dev Transfers `tokenId` coin from `from` to `to`.
     *
     * WARNING: Usage of this method is discouraged, use {safeTransferFrom} whenever possible.
     *
     * Requirements:
     *
     * - `from` cannot be the zero wallet address.
     * - `to` cannot be the zero wallet address.
     * - `tokenId` coin must be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this coin by either {approve} or {setApprovalForAll}.
     *
     * Emits a {Send} event.
     */
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;

    /**
     * @dev Gives permission to `to` to Send `tokenId` coin to another account.
     * The approval is cleared when the coin is transferred.
     *
     * Only a single account can be approved at a time, so approving the zero wallet address clears previous approvals.
     *
     * Requirements:
     *
     * - The caller must own the coin or be an approved operator.
     * - `tokenId` must exist.
     *
     * Emits an {Approval} event.
     */
    function approve(address to, uint256 tokenId) external;

    /**
     * @dev Returns the account approved for `tokenId` coin.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */

    function getApproved(uint256 tokenId) external view returns (address operator);

    /**
     * @dev Approve or remove `operator` as an operator for the caller.
     * Operators can call {transferFrom} or {safeTransferFrom} for any coin owned by the caller.
     *
     * Requirements:
     *
     * - The `operator` cannot be the caller.
     *
     * Emits an {ApprovalForAll} event.
     */
    function setApprovalForAll(address operator, bool _approved) external;

    /**
     * @dev Returns if the `operator` is allowed to manage all of the assets of `owner`.
     *
     * See {setApprovalForAll}
     */
    function isApprovedForAll(address owner, address operator) external view returns (bool);

    /**
     * @dev Safely transfers `tokenId` coin from `from` to `to`.
     *
     * Requirements:
     *
     * - `from` cannot be the zero wallet address.
     * - `to` cannot be the zero wallet address.
     * - `tokenId` coin must exist and be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this coin by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart smart contract, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe Send.
     *
     * Emits a {Send} event.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}




/**
 * @dev String operations.
 */
library Strings {
    bytes16 private constant _HEX_SYMBOLS = "0123456789abcdef";

    /**
     * @dev Converts a `uint256` to its ASCII `string` decimal representation.
     */
    function toString(uint256 value) internal pure returns (string memory) {
        // Inspired by OraclizeAPI's implementation - MIT licence
        // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (value == 0) {
            return "0";
        }
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;

        }
        return string(buffer);
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation.
     */
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0x00";
        }
        uint256 temp = value;
        uint256 length = 0;
        while (temp != 0) {
            length++;
            temp >>= 8;
        }
        return toHexString(value, length);
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation with fixed length.
     */
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[value & 0xf];
            value >>= 4;
        }
        require(value == 0, "Strings: hex length insufficient");
        return string(buffer);
    }
}




/*
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This smart contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}









/**
 * @dev smart contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * By default, the owner account will be the one that deploys the smart contract. This
 * can later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
abstract contract Ownable is Context {
    address private _owner;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /**
     * @dev Initializes the smart contract setting the deployer as the initial owner.
     */
    constructor() {
        _setOwner(_msgSender());
    }

    /**
     * @dev Returns the wallet address of the current owner.
     */
    function owner() public view virtual returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }

    /**
     * @dev Leaves the smart contract without owner. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current owner.
     *
     * NOTE: Renouncing ownership will leave the smart contract without an owner,
     * thereby removing any functionality that is only available to the owner.
     */
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(address(0));
    }

    /**
     * @dev Transfers ownership of the smart contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _setOwner(newOwner);
    }

    function _setOwner(address newOwner) private {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}





/**
 * @dev smart contract module that helps prevent reentrant calls to a method.
 *
 * Inheriting from `ReentrancyGuard` will make the {nonReentrant} modifier
 * available, which can be applied to functions to make sure there are no nested
 * (reentrant) calls to them.
 *
 * Note that because there is a single `nonReentrant` guard, functions marked as
 * `nonReentrant` may not call one another. This can be worked around by making
 * those functions `private`, and then adding `external` `nonReentrant` entry
 * points to them.
 *
 * TIP: If you would like to learn more about reentrancy and alternative ways
 * to protect against it, check out our blog post
 * https://blog.openzeppelin.com/reentrancy-after-istanbul/[Reentrancy After Istanbul].
 */
abstract contract ReentrancyGuard {
    // Booleans are more expensive than uint256 or any type that takes up a full
    // word because each write operation emits an extra SLOAD to first read the
    // slot's contents, replace the bits taken up by the boolean, and then write
    // back. This is the compiler's defense against smart contract upgrades and
    // pointer aliasing, and it cannot be disabled.

    // The values being non-zero value makes deployment a bit more expensive,
    // but in exchange the refund on every call to nonReentrant will be lower in
    // amount. Since refunds are capped to a percentage of the total
    // transaction's gas, it is best to keep them low in cases like this one, to
    // increase the likelihood of the full refund coming into effect.
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;

    uint256 private _status;

    constructor() {
        _status = _NOT_ENTERED;
    }

    /**
     * @dev Prevents a smart contract from calling itself, directly or indirectly.
     * Calling a `nonReentrant` method from another `nonReentrant`
     * method is not supported. It is possible to prevent this from happening
     * by making the `nonReentrant` method external, and make it call a
     * `private` method that does the actual work.
     */
    modifier nonReentrant() {
        // On the first call to nonReentrant, _notEntered will be true
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");

        // Any calls to nonReentrant after this point will fail

        _status = _ENTERED;

        _;

        // By storing the original value once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _status = _NOT_ENTERED;
    }
}














/**
 * @title ERC721 coin receiver interface
 * @dev Interface for any smart contract that wants to support safeTransfers
 * from ERC721 asset contracts.
 */
interface IERC721Receiver {
    /**
     * @dev Whenever an {IERC721} `tokenId` coin is transferred to this smart contract via {IERC721-safeTransferFrom}
     * by `operator` from `from`, this method is called.
     *
     * It must return its Solidity selector to confirm the coin Send.
     * If any other value is returned or the interface is not implemented by the recipient, the Send will be reverted.
     *
     * The selector can be obtained in Solidity with `IERC721.onERC721Received.selector`.
     */
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}







/**
 * @title ERC-721 Non-Fungible coin Standard, optional metadata extension
 * @dev See https://eips.ethereum.org/EIPS/eip-721
 */
interface IERC721Metadata is IERC721 {
    /**
     * @dev Returns the coin collection name.
     */
    function name() external view returns (string memory);

    /**
     * @dev Returns the coin collection symbol.
     */
    function symbol() external view returns (string memory);

    /**
     * @dev Returns the Uniform Resource Identifier (URI) for `tokenId` coin.
     */
    function tokenURI(uint256 tokenId) external view returns (string memory);
}





/**
 * @dev Collection of functions related to the wallet address type
 */
library Address {
    /**
     * @dev Returns true if `account` is a smart contract.
     *
     * [IMPORTANT]
     * ====
     * It is unsafe to assume that an wallet address for which this method returns
     * false is an externally-owned account (EOA) and not a smart contract.
     *
     * Among others, `isContract` will return false for the following
     * types of addresses:
     *
     *  - an externally-owned account
     *  - a smart contract in construction
     *  - an wallet address where a smart contract will be created
     *  - an wallet address where a smart contract lived, but was destroyed
     * ====
     */
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        assembly {
            size := extcodesize(account)
        }
        return size > 0;
    }

    /**
     * @dev Replacement for Solidity's `Send`: sends `amount` wei to
     * `recipient`, forwarding all available gas and reverting on errors.
     *
     * https://eips.ethereum.org/EIPS/eip-1884[EIP1884] increases the gas cost
     * of certain opcodes, possibly making contracts go over the 2300 gas limit
     * imposed by `Send`, making them unable to receive funds via
     * `Send`. {sendValue} removes this limitation.
     *
     * https://diligence.consensys.net/posts/2019/09/stop-using-soliditys-Send-now/[Learn more].
     *
     * IMPORTANT: because control is transferred to `recipient`, care must be
     * taken to not create reentrancy vulnerabilities. Consider using
     * {ReentrancyGuard} or the
     * https://solidity.readthedocs.io/en/v0.5.11/security-considerations.html#use-the-checks-effects-interactions-pattern[checks-effects-interactions pattern].
     */
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }

    /**
     * @dev Performs a Solidity method call using a low level `call`. A
     * plain `call` is an unsafe replacement for a method call: use this
     * method instead.
     *
     * If `target` reverts with a revert reason, it is bubbled up by this
     * method (like regular Solidity method calls).
     *
     * Returns the raw returned data. To convert to the expected return value,
     * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
     *
     * Requirements:
     *
     * - `target` must be a smart contract.
     * - calling `target` with `data` must not revert.
     *
     * _Available since v3.1._
     */
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }

    /**
     * @dev Same as {xref-wallet address-functionCall-wallet address-bytes-}[`functionCall`], but with
     * `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }

    /**
     * @dev Same as {xref-wallet address-functionCall-wallet address-bytes-}[`functionCall`],
     * but also transferring `value` wei to `target`.
     *
     * Requirements:
     *
     * - the calling smart contract must have an ETH amount of at least `value`.
     * - the called Solidity method must be `payable`.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }

    /**
     * @dev Same as {xref-wallet address-functionCallWithValue-wallet address-bytes-uint256-}[`functionCallWithValue`], but
     * with `errorMessage` as a fallback revert reason when `target` reverts.
     *
     * _Available since v3.1._
     */
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        require(isContract(target), "Address: call to non-contract");

        (bool success, bytes memory returndata) = target.call{value: value}(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @dev Same as {xref-wallet address-functionCall-wallet address-bytes-}[`functionCall`],
     * but performing a static call.
     *
     * _Available since v3.3._
     */
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }

    /**
     * @dev Same as {xref-wallet address-functionCall-wallet address-bytes-string-}[`functionCall`],
     * but performing a static call.
     *
     * _Available since v3.3._
     */
    function functionStaticCall(
        address target,

        bytes memory data,
        string memory errorMessage
    ) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-contract");

        (bool success, bytes memory returndata) = target.staticcall(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }

    /**
     * @dev Same as {xref-wallet address-functionCall-wallet address-bytes-}[`functionCall`],
     * but performing a delegate call.
     *
     * _Available since v3.4._
     */
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }

    /**
     * @dev Same as {xref-wallet address-functionCall-wallet address-bytes-string-}[`functionCall`],
     * but performing a delegate call.
     *
     * _Available since v3.4._
     */
    function functionDelegateCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(isContract(target), "Address: delegate call to non-contract");

        (bool success, bytes memory returndata) = target.delegatecall(data);
        return _verifyCallResult(success, returndata, errorMessage);
    }

    function _verifyCallResult(
        bool success,
        bytes memory returndata,
        string memory errorMessage
    ) private pure returns (bytes memory) {
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly

                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
            } else {
                revert(errorMessage);
            }
        }
    }

}









/**
 * @dev Implementation of the {IERC165} interface.
 *
 * Contracts that want to implement ERC165 should inherit from this smart contract and override {supportsInterface} to check
 * for the additional interface id that will be supported. For example:
 *
 * ```solidity
 * method supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
 *     return interfaceId == type(MyInterface).interfaceId || super.supportsInterface(interfaceId);
 * }
 * ```
 *
 * Alternatively, {ERC165Storage} provides an easier to use but more expensive implementation.
 */
abstract contract ERC165 is IERC165 {
    /**
     * @dev See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {

        return interfaceId == type(IERC165).interfaceId;
    }
}


/**
 * @dev Implementation of https://eips.ethereum.org/EIPS/eip-721[ERC721] Non-Fungible coin Standard, including
 * the Metadata extension, but not including the Enumerable extension, which is available separately as
 * {ERC721Enumerable}.
 */
contract ERC721 is Context, ERC165, IERC721, IERC721Metadata {
    using Address for address;
    using Strings for uint256;

    // coin name
    string private _name;

    // coin symbol
    string private _symbol;

    // Mapping from coin ID to owner wallet address
    mapping(uint256 => address) private _owners;

    // Mapping owner wallet address to coin count
    mapping(address => uint256) private _balances;

    // Mapping from coin ID to approved wallet address
    mapping(uint256 => address) private _tokenApprovals;

    // Mapping from owner to operator approvals
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    /**
     * @dev Initializes the smart contract by setting a `name` and a `symbol` to the coin collection.
     */
    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }

    /**
     * @dev See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns (bool) {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            super.supportsInterface(interfaceId);
    }

    /**
     * @dev See {IERC721-balanceOf}.
     */
    function balanceOf(address owner) public view virtual override returns (uint256) {
        require(owner != address(0), "ERC721: balance query for the zero address");
        return _balances[owner];
    }

    /**
     * @dev See {IERC721-ownerOf}.
     */
    function ownerOf(uint256 tokenId) public view virtual override returns (address) {

        address owner = _owners[tokenId];
        require(owner != address(0), "ERC721: owner query for nonexistent token");
        return owner;
    }

    /**
     * @dev See {IERC721Metadata-name}.
     */
    function name() public view virtual override returns (string memory) {
        return _name;

    }

    /**
     * @dev See {IERC721Metadata-symbol}.
     */
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }

    /**
     * @dev See {IERC721Metadata-tokenURI}.
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");

        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 ? string(abi.encodePacked(baseURI, tokenId.toString())) : "";
    }

    /**
     * @dev Base URI for computing {tokenURI}. If set, the resulting URI for each
     * coin will be the concatenation of the `baseURI` and the `tokenId`. Empty
     * by default, can be overriden in child contracts.
     */
    function _baseURI() internal view virtual returns (string memory) {
        return "";
    }

    /**
     * @dev See {IERC721-approve}.
     */
    function approve(address to, uint256 tokenId) public virtual override {
        address owner = ERC721.ownerOf(tokenId);

        require(to != owner, "ERC721: approval to current owner");

        require(
            _msgSender() == owner || isApprovedForAll(owner, _msgSender()),
            "ERC721: approve caller is not owner nor approved for all"
        );

        _approve(to, tokenId);
    }

    /**
     * @dev See {IERC721-getApproved}.
     */
    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        require(_exists(tokenId), "ERC721: approved query for nonexistent token");

        return _tokenApprovals[tokenId];
    }

    /**
     * @dev See {IERC721-setApprovalForAll}.
     */
    function setApprovalForAll(address operator, bool approved) public virtual override {
        require(operator != _msgSender(), "ERC721: approve to caller");

        _operatorApprovals[_msgSender()][operator] = approved;
        emit ApprovalForAll(_msgSender(), operator, approved);
    }

    /**
     * @dev See {IERC721-isApprovedForAll}.
     */
    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }

    /**
     * @dev See {IERC721-transferFrom}.
     */
    function transferFrom(
        address from,
        address to,

        uint256 tokenId

    ) public virtual override {
        //solhint-disable-next-line max-line-length
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");

        _transfer(from, to, tokenId);
    }

    /**
     * @dev See {IERC721-safeTransferFrom}.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }

    /**
     * @dev See {IERC721-safeTransferFrom}.
     */
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data

    ) public virtual override {
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");
        _safeTransfer(from, to, tokenId, _data);
    }

    /**
     * @dev Safely transfers `tokenId` coin from `from` to `to`, checking first that smart contract recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     *
     * `_data` is additional data, it has no specified format and it is sent in call to `to`.
     *
     * This internal method is equivalent to {safeTransferFrom}, and can be used to e.g.
     * implement alternative mechanisms to perform coin Send, such as signature-based.
     *
     * Requirements:
     *
     * - `from` cannot be the zero wallet address.
     * - `to` cannot be the zero wallet address.
     * - `tokenId` coin must exist and be owned by `from`.
     * - If `to` refers to a smart smart contract, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe Send.
     *
     * Emits a {Send} event.
     */
    function _safeTransfer(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) internal virtual {

        _transfer(from, to, tokenId);
        require(_checkOnERC721Received(from, to, tokenId, _data), "ERC721: transfer to non ERC721Receiver implementer");
    }

    /**
     * @dev Returns whether `tokenId` exists.
     *
     * Tokens can be managed by their owner or approved accounts via {approve} or {setApprovalForAll}.
     *
     * Tokens start existing when they are minted (`_mint`),
     * and stop existing when they are burned (`_burn`).
     */
    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return _owners[tokenId] != address(0);
    }

    /**
     * @dev Returns whether `spender` is allowed to manage `tokenId`.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        require(_exists(tokenId), "ERC721: operator query for nonexistent token");

        address owner = ERC721.ownerOf(tokenId);
        return (spender == owner || getApproved(tokenId) == spender || isApprovedForAll(owner, spender));
    }

    /**
     * @dev Safely mints `tokenId` and transfers it to `to`.
     *
     * Requirements:
     *
     * - `tokenId` must not exist.
     * - If `to` refers to a smart smart contract, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe Send.
     *
     * Emits a {Send} event.
     */
    function _safeMint(address to, uint256 tokenId) internal virtual {
        _safeMint(to, tokenId, "");
    }

    /**
     * @dev Same as {xref-ERC721-_safeMint-wallet address-uint256-}[`_safeMint`], with an additional `data` parameter which is
     * forwarded in {IERC721Receiver-onERC721Received} to smart contract recipients.
     */
    function _safeMint(
        address to,
        uint256 tokenId,
        bytes memory _data
    ) internal virtual {
        _mint(to, tokenId);
        require(
            _checkOnERC721Received(address(0), to, tokenId, _data),

            "ERC721: transfer to non ERC721Receiver implementer"
        );
    }

    /**
     * @dev Mints `tokenId` and transfers it to `to`.
     *
     * WARNING: Usage of this method is discouraged, use {_safeMint} whenever possible
     *
     * Requirements:
     *
     * - `tokenId` must not exist.
     * - `to` cannot be the zero wallet address.
     *
     * Emits a {Send} event.
     */
    function _mint(address to, uint256 tokenId) internal virtual {
        require(to != address(0), "ERC721: mint to the zero address");
        require(!_exists(tokenId), "ERC721: token already minted");

        _beforeTokenTransfer(address(0), to, tokenId);

        _balances[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(address(0), to, tokenId);
    }

    /**
     * @dev Destroys `tokenId`.
     * The approval is cleared when the coin is burned.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     *
     * Emits a {Send} event.
     */
    function _burn(uint256 tokenId) internal virtual {
        address owner = ERC721.ownerOf(tokenId);

        _beforeTokenTransfer(owner, address(0), tokenId);

        // Clear approvals
        _approve(address(0), tokenId);

        _balances[owner] -= 1;
        delete _owners[tokenId];

        emit Transfer(owner, address(0), tokenId);

    }

    /**
     * @dev Transfers `tokenId` from `from` to `to`.
     *  As opposed to {transferFrom}, this imposes no restrictions on msg.sender.
     *
     * Requirements:
     *
     * - `to` cannot be the zero wallet address.
     * - `tokenId` coin must be owned by `from`.
     *
     * Emits a {Send} event.
     */
    function _transfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {
        require(ERC721.ownerOf(tokenId) == from, "ERC721: transfer of token that is not own");

        require(to != address(0), "ERC721: transfer to the zero address");

        _beforeTokenTransfer(from, to, tokenId);

        // Clear approvals from the previous owner
        _approve(address(0), tokenId);

        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(from, to, tokenId);
    }

    /**
     * @dev Approve `to` to operate on `tokenId`
     *
     * Emits a {Approval} event.
     */
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ERC721.ownerOf(tokenId), to, tokenId);
    }

    /**
     * @dev Internal method to invoke {IERC721Receiver-onERC721Received} on a target wallet address.
     * The call is not executed if the target wallet address is not a smart contract.
     *
     * @param from wallet address representing the previous owner of the given coin ID
     * @param to target wallet address that will receive the tokens
     * @param tokenId uint256 ID of the coin to be transferred
     * @param _data bytes optional data to send along with the call
     * @return bool whether the call correctly returned the expected magic value
     */
    function _checkOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) private returns (bool) {
        if (to.isContract()) {
            try IERC721Receiver(to).onERC721Received(_msgSender(), from, tokenId, _data) returns (bytes4 retval) {
                return retval == IERC721Receiver(to).onERC721Received.selector;
            } catch (bytes memory reason) {
                if (reason.length == 0) {
                    revert("ERC721: transfer to non ERC721Receiver implementer");
                } else {
                    assembly {
                        revert(add(32, reason), mload(reason))
                    }
                }
            }
        } else {
            return true;
        }
    }

    /**
     * @dev Hook that is called before any coin Send. This includes minting
     * and burning.
     *
     * Calling conditions:
     *
     * - When `from` and `to` are both non-zero, ``from``'s `tokenId` will be
     * transferred to `to`.
     * - When `from` is zero, `tokenId` will be minted for `to`.
     * - When `to` is zero, ``from``'s `tokenId` will be burned.
     * - `from` and `to` are never both zero.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {}
}







/**
 * @title ERC-721 Non-Fungible coin Standard, optional enumeration extension
 * @dev See https://eips.ethereum.org/EIPS/eip-721
 */
interface IERC721Enumerable is IERC721 {
    /**
     * @dev Returns the total amount of tokens stored by the smart contract.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns a coin ID owned by `owner` at a given `index` of its coin list.
     * Use along with {balanceOf} to enumerate all of ``owner``'s tokens.
     */
    function tokenOfOwnerByIndex(address owner, uint256 index) external view returns (uint256 tokenId);

    /**
     * @dev Returns a coin ID at a given `index` of all the tokens stored by the smart contract.
     * Use along with {totalSupply} to enumerate all tokens.
     */
    function tokenByIndex(uint256 index) external view returns (uint256);
}


/**
 * @dev This implements an optional extension of {ERC721} defined in the EIP that adds
 * enumerability of all the coin ids in the smart contract as well as all coin ids owned by each
 * account.
 */
abstract contract ERC721Enumerable is ERC721, IERC721Enumerable {
    // Mapping from owner to list of owned coin IDs
    mapping(address => mapping(uint256 => uint256)) private _ownedTokens;

    // Mapping from coin ID to index of the owner tokens list
    mapping(uint256 => uint256) private _ownedTokensIndex;

    // Array with all coin ids, used for enumeration
    uint256[] private _allTokens;

    // Mapping from coin id to position in the allTokens array
    mapping(uint256 => uint256) private _allTokensIndex;

    /**
     * @dev See {IERC165-supportsInterface}.
     */
    function supportsInterface(bytes4 interfaceId) public view virtual override(IERC165, ERC721) returns (bool) {
        return interfaceId == type(IERC721Enumerable).interfaceId || super.supportsInterface(interfaceId);
    }

    /**
     * @dev See {IERC721Enumerable-tokenOfOwnerByIndex}.
     */
    function tokenOfOwnerByIndex(address owner, uint256 index) public view virtual override returns (uint256) {
        require(index < ERC721.balanceOf(owner), "ERC721Enumerable: owner index out of bounds");
        return _ownedTokens[owner][index];
    }

    /**
     * @dev See {IERC721Enumerable-totalSupply}.
     */
    function totalSupply() public view virtual override returns (uint256) {
        return _allTokens.length;
    }

    /**
     * @dev See {IERC721Enumerable-tokenByIndex}.
     */
    function tokenByIndex(uint256 index) public view virtual override returns (uint256) {
        require(index < ERC721Enumerable.totalSupply(), "ERC721Enumerable: global index out of bounds");
        return _allTokens[index];
    }

    /**
     * @dev Hook that is called before any coin Send. This includes minting
     * and burning.
     *
     * Calling conditions:
     *
     * - When `from` and `to` are both non-zero, ``from``'s `tokenId` will be
     * transferred to `to`.
     * - When `from` is zero, `tokenId` will be minted for `to`.
     * - When `to` is zero, ``from``'s `tokenId` will be burned.
     * - `from` cannot be the zero wallet address.
     * - `to` cannot be the zero wallet address.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 tokenId

    ) internal virtual override {
        super._beforeTokenTransfer(from, to, tokenId);

        if (from == address(0)) {
            _addTokenToAllTokensEnumeration(tokenId);
        } else if (from != to) {
            _removeTokenFromOwnerEnumeration(from, tokenId);

        }
        if (to == address(0)) {
            _removeTokenFromAllTokensEnumeration(tokenId);
        } else if (to != from) {
            _addTokenToOwnerEnumeration(to, tokenId);
        }
    }

    /**
     * @dev Private method to add a coin to this extension's ownership-tracking data structures.
     * @param to wallet address representing the new owner of the given coin ID
     * @param tokenId uint256 ID of the coin to be added to the tokens list of the given wallet address
     */
    function _addTokenToOwnerEnumeration(address to, uint256 tokenId) private {
        uint256 length = ERC721.balanceOf(to);
        _ownedTokens[to][length] = tokenId;
        _ownedTokensIndex[tokenId] = length;
    }

    /**
     * @dev Private method to add a coin to this extension's coin tracking data structures.
     * @param tokenId uint256 ID of the coin to be added to the tokens list
     */
    function _addTokenToAllTokensEnumeration(uint256 tokenId) private {
        _allTokensIndex[tokenId] = _allTokens.length;
        _allTokens.push(tokenId);
    }

    /**
     * @dev Private method to remove a coin from this extension's ownership-tracking data structures. Note that
     * while the coin is not assigned a new owner, the `_ownedTokensIndex` mapping is _not_ updated: this allows for
     * gas optimizations e.g. when performing a Send operation (avoiding double writes).
     * This has O(1) time complexity, but alters the order of the _ownedTokens array.
     * @param from wallet address representing the previous owner of the given coin ID
     * @param tokenId uint256 ID of the coin to be removed from the tokens list of the given wallet address
     */
    function _removeTokenFromOwnerEnumeration(address from, uint256 tokenId) private {
        // To prevent a gap in from's tokens array, we store the last coin in the index of the coin to delete, and
        // then delete the last slot (swap and pop).

        uint256 lastTokenIndex = ERC721.balanceOf(from) - 1;
        uint256 tokenIndex = _ownedTokensIndex[tokenId];

        // When the coin to delete is the last coin, the swap operation is unnecessary
        if (tokenIndex != lastTokenIndex) {
            uint256 lastTokenId = _ownedTokens[from][lastTokenIndex];

            _ownedTokens[from][tokenIndex] = lastTokenId; // Move the last token to the slot of the to-delete token
            _ownedTokensIndex[lastTokenId] = tokenIndex; // Update the moved token's index
        }

        // This also deletes the contents at the last position of the array

        delete _ownedTokensIndex[tokenId];
        delete _ownedTokens[from][lastTokenIndex];
    }

    /**
     * @dev Private method to remove a coin from this extension's coin tracking data structures.
     * This has O(1) time complexity, but alters the order of the _allTokens array.
     * @param tokenId uint256 ID of the coin to be removed from the tokens list
     */
    function _removeTokenFromAllTokensEnumeration(uint256 tokenId) private {
        // To prevent a gap in the tokens array, we store the last coin in the index of the coin to delete, and
        // then delete the last slot (swap and pop).

        uint256 lastTokenIndex = _allTokens.length - 1;
        uint256 tokenIndex = _allTokensIndex[tokenId];

        // When the coin to delete is the last coin, the swap operation is unnecessary. However, since this occurs so
        // rarely (when the last minted coin is burnt) that we still do the swap here to avoid the gas cost of adding
        // an 'if' statement (like in _removeTokenFromOwnerEnumeration)
        uint256 lastTokenId = _allTokens[lastTokenIndex];

        _allTokens[tokenIndex] = lastTokenId; // Move the last token to the slot of the to-delete token
        _allTokensIndex[lastTokenId] = tokenIndex; // Update the moved token's index

        // This also deletes the contents at the last position of the array
        delete _allTokensIndex[tokenId];
        _allTokens.pop();
    }
}

interface CharacterInterface {
    function balanceOf(address owner) external view returns (uint256 balance);
}

interface LootInterface {
    function ownerOf(uint256 tokenId) external view returns (address owner);
    function balanceOf(address owner) external view returns (uint256 balance);
}


contract NubiruLOOT is ERC721Enumerable, ReentrancyGuard, Ownable {
    
        uint256 private currentId = 8888;
        
        uint256 private uniqueId = (random("WORLDEATERUNIQUEID")%12000)+1;
        bool public uniqueMinted = false;

        uint256 public price = 33000000000000000; //0.033 ETH
        uint256 public characterPrice = 15000000000000000; //0.015 ETH

        //Loot smart contract
        address public lootAddress = 0xFF9C1b15B16263C61d017ee9F65C50e4AE0113D7;
        LootInterface public lootContract = LootInterface(lootAddress);
        
        //Characters smart contract
        address public characterAddress = 0x7403AC30DE7309a0bF019cdA8EeC034a5507cbB3;
        CharacterInterface public characterContract = CharacterInterface(characterAddress);
        
        mapping(uint256 => bool) public claimedWithLoot;
        
        string[] private commonDescriptors = [
        "Empty",
        "Chilling",
        "Clammy",
        "cramped",
        "Rotten",
        "Rusty",
        "Deserted",
        "Gloomy",
        "Dark",
        "Bright",
        "Hot",
        "Slippery",
        "Slimy",
        "Sandy",
        "Cold",
        "Damp",
        "Fancy",
        "Remote",
        "Regal",
        "Small",
        "Big",
        "Charming",
        "Quiet",
        "Dirty",
        "Traditional",
        "Sunny",
        "Disgusting",
        "Stinking",
        "Draining"
    ];
    
        string[] private rareDescriptors = [
        "Filthy",
        "Frozen",
        "Decaying",
        "Neglected",
        "Weathered And Tough",
        "Magical",

        "Spongy and Wet",

        "Large And Bright",
        "Creepy",
        "Ancient",
        "Mystical",
        "Strange and Mysterious",
        "Ineffable",
        "Radiant"
    ];
    
        string[] private legendaryDescriptors = [
        "Dilapidated",
        "Petrifying",
        "Shadowy and Silent",
        "Twisted",
        "Repulsive",
        "Misty and Murky",
        "Glowing",
        "Enchanted"
    ];
    
        string[] private commonLocations = [
        "Dungeon",
        "Courtyard",
        "Forest",
        "Basement",
        "Room",
        "Field",
        "Meadows",
        "Dark closet",
        "General Store",
        "Swamp",
        "Vast Desert",
        "Goblin Valley",
        "Sewer Tunnel",
        "Ruined City",
        "Watch Tower",
        "Cave",
        "Empty Stairwell",
        "Mountain cave",
        "Goblin encampment",
        "Town Market",
        "Wooded Grove",
        "Coastal Clearing"
    ];
    
        string[] private rareLocations = [
        "Tower",
        "Abandoned Village",
        "Iron Woods",
        "Elven Forest",
        "Dark Plains",
        "High Castle",
        "Wizard Tower",
        "Abandoned Castle",
        "Toll Bridge",
        "Magical Island",
        "Lighthouse",
        "Forge",
        "Volcano Tube",
        "Wistful Wild",
        "Lair of a Giant",
        "Badland Highway"
    ];
    
        string[] private legendaryLocations = [
        "Hidden Temple",
        "Giant Castle",
        "Enchanted Dungeon",
        "Gold Bank",
        "Bustling Barracks",
        "Mighty Citadel",
        "Sacred Sanctuary",
        "Fungal Forrest",
        "Place Between Time",
        "Astral Plane",
        "Pocket Dimension",
        "Ghost Ship"
    ];
    
        string[] private uniqueLocations = [
        '<tspan fill="gold">The Edge of Time and Space</tspan>'
    ];
    
        string[] private commonCreatures = [
        "Goblin",
        "Troll",
        "Wolf",
        "Wizard",
        "Spider",
        "Zombie",
        "City Guard",
        "Cave slime",
        "Thug",
        "Troll Runt",
        "Dwarf",
        "Mugger",
        "Grizzly Bear",
        "Giant Spider",
        "Wild Dog",
        "Wraith",
        "Minotaur",
        "Ghoul",
        "Mudskipper",
        "Giant Scorpion",
        "Giant Rat",
        "Sphinx",
        "Vampire",
        "Basilisks",
        "Orc"
    ];
    
        string[] private rareCreatures = [
        "Hobgoblin",
        "Seething Devil",
        "Hellhound",
        "Cyclops",
        "Ice Dragon",
        "Fire Dragon",
        "Skeleton Dragon",
        "Werewolf",
        "Great Demon",
        "Mummy",
        "Abyssal Demon",
        "ice Prince",
        "Scarab Swarm",
        "High Priest",
        "Gargoyle",
        "Night Shifter",
        "High Elf",
        "Night Elf"
    ];
    
        string[] private legendaryCreatures = [
        "Yeti",
        "Lich King",
        "Kraken",
        "Dark Wyvern",
        "Revenant Beast",
        "Shadow Lord",
        "Onyx Warlord",
        "Zombie Lord",
        "Scarab Queen",
        "Wyvern of Undying"
    ];
    
        string[] private uniqueCreatures = [
        '<tspan fill="gold">The Great World Eater</tspan>'
    ];
        
        string[] private creatureDescriptors = [
        '<tspan fill="red">Supreme</tspan>',
        '<tspan fill="darkviolet">Exalted</tspan>',
        '<tspan fill="crimson">Enraged</tspan>',

        '<tspan fill="greenyellow">Diseased</tspan>',
        '<tspan fill="lightsalmon">Gigantic</tspan>',
        '<tspan fill="orangered">Firey</tspan>',
        '<tspan fill="goldenrod">Ancient</tspan>',
        '<tspan fill="darkmagenta">Cursed</tspan>',
        '<tspan fill="aquamarine">Flying</tspan>',
        '<tspan fill="slategrey">Invisible</tspan>',
        '<tspan fill="firebrick">Engulfed</tspan>',
        '<tspan fill="steelblue">Frost</tspan>'
    ];
    

    receive() external payable {}
        
    
    function random(string memory input) internal pure returns (uint256) {
        return uint256(keccak256(abi.encodePacked(input)));

    }

    
    
    //returns a location in svg format <text>output</text>

    function pluckLocation(uint256 tokenId) internal view returns (string memory, uint256) {
        uint256 rarity = 0;
        
        uint256 rand1 = random(string(abi.encodePacked("LOCATION", toString(tokenId))));
        uint256 rand2 = random(string(abi.encodePacked("LOCATIONDESCRIPTOR", toString(tokenId))));
        
        string memory suffix = '</text>';
        
        string memory location;

        string memory descriptor;
        string memory output;
        
        uint256 locationRarity = rand1 % 100; //0-99
        
        if(locationRarity < 60)
        {
            //common
            rarity = rarity + 1;
            location = commonLocations[rand1 % commonLocations.length];
        }
        else if(locationRarity < 90)
        {
            //rare
            rarity = rarity + 5;
            location = rareLocations[rand1 % rareLocations.length];
        }
        else
        {
            //legendary
            rarity = rarity + 15;
            location = legendaryLocations[rand1 % legendaryLocations.length];
        }
        
        uint256 descriptorRarity = rand2 % 100;
        
        if(descriptorRarity < 60)
        {
            //common

            rarity = rarity + 1;
            descriptor = commonDescriptors[rand2 % commonDescriptors.length];
        }
        else if(descriptorRarity < 90)
        {
            //rare
            rarity = rarity + 5;
            descriptor = rareDescriptors[rand2 % rareDescriptors.length];
        }
        else
        {
            //legendary
            rarity = rarity + 15;
            descriptor = legendaryDescriptors[rand2 % legendaryDescriptors.length];
        }
        output = string(abi.encodePacked(descriptor, " ", location, suffix));
        
        return (output , rarity);
    }
    
    function pluckCreature(uint256 tokenId, uint256 yValue) internal view returns (string memory, uint256) {
        uint256 rarity = 0;
        
        uint256 rand1 = random(string(abi.encodePacked("CREATURE", toString(tokenId))));
        uint256 rand2 = random(string(abi.encodePacked("CREATUREMODIFIER", toString(tokenId))));
        
        string memory prefix = string(abi.encodePacked('<text x="30" y="', toString(yValue), '" class="base">'));
        string memory suffix = '</text>';
        
        string memory creature;
        string memory output;
        
        uint256 creatureRarity = rand1 % 100; //0-99
        
        if(creatureRarity < 60)
        {
            //common
            rarity = rarity + 1;
            creature = commonCreatures[rand1 % commonCreatures.length];
        }
        else if(creatureRarity < 90)
        {
            //rare
            rarity = rarity + 5;
            creature = rareCreatures[rand1 % rareCreatures.length];
        }

        else
        {
            //legendary
            rarity = rarity + 15;
            creature = legendaryCreatures[rand1 % legendaryCreatures.length];
        }
        
        if((rand2 % 100) < 10) //add a descriptr
        {
            rarity = rarity + 15;
            creature = string(abi.encodePacked(creatureDescriptors[rand2 % creatureDescriptors.length], " ", creature));
        }
        output = string(abi.encodePacked(prefix, creature, suffix));
        
        
        return (output, rarity);
    }
    
    function getRarityLevel(uint256 rarity) internal view returns (string memory) {
        if(rarity < 20)
        {
            return("Common");
        }
        else if(rarity < 35)
        {
            return("Rare");
        }
        else if(rarity < 55)
        {
            return("Legendary");
        }
        else
        {
            return("Godlike");
        }
    }
    
    function getNumCreatures(uint256 tokenId) internal view returns (uint256)
    {
        uint256 rand1 = random(string(abi.encodePacked("CREATURE", toString(tokenId))));
        
        uint256 numberRarity = rand1 % 100;
        
        if(numberRarity < 50)
        {
            return 2;
        }
        else if(numberRarity < 80)
        {
            return 3;
        }
        else if(numberRarity < 95)
        {
            return 4;
        }
        else
        {

            return 5;
        }
    }

    function tokenURI(uint256 tokenId) override public view returns (string memory) {
        string[8] memory parts;
        
        
        uint256 rarity = 0;
        uint256 rarityHolder = 0;
        
        uint256 numCreatures = getNumCreatures(tokenId);
        
        
        parts[0] = '<svg xmlns="http://www.w3.org/2000/svg" preserveAspectRatio="xMinYMin meet" viewBox="0 0 350 350"><style>.base { fill: white; font-family: serif; font-size: 14px; }</style><rect width="100%" height="100%" fill="black" /><text x="10" y="20" class="base">';

        (parts[1], rarity) = pluckLocation(tokenId); //location

        (parts[2], rarityHolder) = pluckCreature(tokenId+12345, 40); //creature 1
        rarity = rarity + rarityHolder;

        (parts[3], rarityHolder) = pluckCreature(tokenId+12345+12345, 60); //creature 2
        rarity = rarity + rarityHolder;
        
         if(numCreatures >= 3)
        {
            (parts[4], rarityHolder) = pluckCreature(tokenId+12345+12345+12345, 80); //creature 3
            rarity = rarity + rarityHolder;
        }
        else
        {
            parts[4] = '';
        }
        
        
         if(numCreatures >= 4)
        {
            (parts[5], rarityHolder) = pluckCreature(tokenId+12345+12345+12345+12345, 100); //creature 4
            rarity = rarity + rarityHolder;
        }
        else

        {
            parts[5] = '';
        }
        

         if(numCreatures >= 5)
        {
            (parts[6], rarityHolder) = pluckCreature(tokenId+12345+12345+12345+12345+12345, 120); //creature 5
            rarity = rarity + rarityHolder;
        }
        else
        {
            parts[6] = '';
        }

        parts[7] = '</svg>';
        
        string memory rarityLevel = getRarityLevel(rarity);
        
        if(tokenId == uniqueId)
        {
            rarityLevel = "1 of 1";
            rarity = 180;
            parts[1] = '<tspan fill="gold">The Edge of Time and Space</tspan></text>';
            parts[2] = '<text x="30" y="40" class="base"><tspan fill="gold">The Great World Eater</tspan></text>';
            parts[3] = '';
            parts[4] = '';
            parts[5] = '';
            parts[6] = '';
        }

        string memory output = string(abi.encodePacked(parts[0], parts[1], parts[2], parts[3], parts[4], parts[5], parts[6], parts[7]));
        
        string memory json = Base64.encode(bytes(string(abi.encodePacked('{"name": "NubiruLOOT #', toString(tokenId), '", "description": "NubiruLOOT are randomized adventure encounters generated and stored on chain. Stats, images, and other functionality are intentionally omitted for others to interpret. Feel free to use NubiruLOOT in any way you want. NubiruLOOT is inspired by and compatible with Loot (for Adventurers) and Characters (for Adventurers)", "image": "data:image/svg+xml;base64,', Base64.encode(bytes(output)), '","attributes":[{"trait_type":"Rarity", "value": "', rarityLevel, '"},{"trait_type": "Rarity Value","value":', toString(rarity), '}]','}'))));
        output = string(abi.encodePacked('data:application/json;base64,', json));
        
        return output;
    }

    function mint() public payable nonReentrant {
        require(currentId < 12000, "No more tokens to mint");
        require(price <= msg.value, "Ether value sent is not correct");
        _safeMint(_msgSender(), currentId);
        if(currentId == uniqueId) uniqueMinted = true;
        currentId = currentId + 1;
    }
    
    function multiMint(uint256 number) public payable nonReentrant {
        require((price * number) <= msg.value, "Ether value sent is not correct");
        require(currentId + number < 12000, "Mint would exceed maximum token amount");
        require(number <= 20, "Cannot mint more than 20 tokens at once");
        for (uint256 i = 0; i < number; i++) {
            _safeMint(msg.sender, currentId);
            if(currentId == uniqueId) uniqueMinted = true;
            currentId = currentId + 1;
        }
    }
    
    function mintWithCharacterOrLoot() public payable nonReentrant {
        require(characterContract.balanceOf(msg.sender) > 0 || lootContract.balanceOf(msg.sender) > 0, "You need either a Loot or Character NFT for discounted minting");
        require(currentId < 12000, "No more tokens to mint");
        require(characterPrice <= msg.value, "Ether value sent is not correct");

        _safeMint(_msgSender(), currentId);
        if(currentId == uniqueId) uniqueMinted = true;
        currentId = currentId + 1;
    }
    
    function multiMintWithCharacterOrLoot(uint256 number) public payable nonReentrant {
        require(characterContract.balanceOf(msg.sender) > 0 || lootContract.balanceOf(msg.sender) > 0, "You need either a Loot or Character NFT for discounted minting");
        require((characterPrice * number) <= msg.value, "Ether value sent is not correct");
        require(currentId + number < 12000, "Mint would exceed maximum token amount");
        require(number <= 20, "Cannot mint more than 20 tokens at once");
        for (uint256 i = 0; i < number; i++) {
            _safeMint(msg.sender, currentId);
            if(currentId == uniqueId) uniqueMinted = true;

            currentId = currentId + 1;
        }
    }
    
    function mintWithLoot(uint256 lootId) public payable nonReentrant {
        require(lootId > 0 && lootId <= 8000, "Token ID invalid");
        require(claimedWithLoot[lootId] == false, "Already claimed with this loot!");
        require(lootContract.ownerOf(lootId) == msg.sender, "Not the owner of this loot");
        _safeMint(_msgSender(), lootId);
        claimedWithLoot[lootId] = true;
    }

    function multiMintWithLoot(uint256[] memory lootIds) public payable nonReentrant {
        for (uint256 i = 0; i < lootIds.length; i++) {
            require(lootContract.ownerOf(lootIds[i]) == msg.sender, "Not the owner of this loot");
            require(claimedWithLoot[lootIds[i]] == false, "Already claimed with this loot!");
            _safeMint(_msgSender(), lootIds[i]);
            claimedWithLoot[lootIds[i]] = true;
        }
    }
    
    function withdraw() public onlyOwner {
        payable(0x4210138dBEDd7E6700Cbdd652c5cCDcFF6B22Cfc).transfer(address(this).balance);

    }
    

    function ownerClaim(uint256 tokenId) public nonReentrant onlyOwner {
        require(tokenId > 12000 && tokenId < 12010, "Token ID invalid");
        _safeMint(owner(), tokenId);
    }
    
    function toString(uint256 value) internal pure returns (string memory) {
    // Inspired by OraclizeAPI's implementation - MIT license
    // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (value == 0) {
            return "0";
        }
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;

            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }
    
    constructor() ERC721("NubiruLOOT", "NUBIRULOOT") Ownable() {}
}

/// [MIT License]
/// @title Base64
/// @notice Provides a method for encoding some bytes in base64
/// @author Brecht Devos <brecht@loopring.org>
library Base64 {
    bytes internal constant TABLE = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

    /// @notice Encodes some bytes to the base64 representation
    function encode(bytes memory data) internal pure returns (string memory) {
        uint256 len = data.length;
        if (len == 0) return "";

        // multiply by 4/3 rounded up
        uint256 encodedLen = 4 * ((len + 2) / 3);

        // Add some extra buffer at the end
        bytes memory result = new bytes(encodedLen + 32);

        bytes memory table = TABLE;

        assembly {
            let tablePtr := add(table, 1)
            let resultPtr := add(result, 32)

            for {
                let i := 0

            } lt(i, len) {

            } {
                i := add(i, 3)
                let input := and(mload(add(data, i)), 0xffffff)

                let out := mload(add(tablePtr, and(shr(18, input), 0x3F)))
                out := shl(8, out)
                out := add(out, and(mload(add(tablePtr, and(shr(12, input), 0x3F))), 0xFF))
                out := shl(8, out)
                out := add(out, and(mload(add(tablePtr, and(shr(6, input), 0x3F))), 0xFF))
                out := shl(8, out)
                out := add(out, and(mload(add(tablePtr, and(input, 0x3F))), 0xFF))
                out := shl(224, out)

                mstore(resultPtr, out)

                resultPtr := add(resultPtr, 4)
            }

            switch mod(len, 3)
            case 1 {
                mstore(sub(resultPtr, 2), shl(240, 0x3d3d))
            }
            case 2 {
                mstore(sub(resultPtr, 1), shl(248, 0x3d))
            }

            mstore(result, encodedLen)
        }

        return string(result);
    }
}