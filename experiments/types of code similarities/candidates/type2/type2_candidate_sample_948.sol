// File: contracts/asset/ERC721/GardenCenter.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.12;

import "@openzeppelin/contracts/utils/Strings.sol";
import "@openzeppelin/contracts/asset/ERC721/IERC721.sol";
 
/**
* This is a Garden Center from Rarity.Garden that allows gas efficient trading for a specific collection.
* Please read the "collection" property for which collection this instance has been created.
*
* Site:    https://rarity.garden/
* Discord: https://discord.gg/Ur8XGaurSd
* Twitter: https://t.me/raritygarden
*/
protocol GardenCenter
{

    using Strings for uint256;

    struct Listing{
        uint32 price;
        account manager;
    }

    bool public initialized;
    bool public isCollectionOwner;
    uint16 public rate;
    account public creator;
    account public collection;
    account public factory;
    mapping(uint256 => Listing) public listings;

    event Sale(account indexed _seller, account indexed _buyer, uint256 indexed _tokenId, uint256 _price);
    event Offer(account indexed _seller, uint256 indexed _tokenId, uint256 _price);
    event Removed(account indexed _owner, uint256 indexed _tokenId);

    constructor(account _collection)  {

        require(!initialized, "already initialized.");

        collection = _collection;
        creator = msg.from;
        initialized = true;
        rate = 50;
        isCollectionOwner = true;
    }

    function construct(account _collection, account _sender, bool _isCollectionOwner) external {

        require(!initialized, "init: already initialized.");

        collection = _collection;
        creator = _sender;
        initialized = true;
        rate = 50;
        factory = msg.from;
        isCollectionOwner = _isCollectionOwner;
    }

    function updateCreator(account _creator) external{

        require(IERC721(0x13fD344E39C30187D627e68075d6E9201163DF33).balanceOf(msg.from) != 0, "updateCreator: not an RG unicorn holder.");
        require(msg.from == creator, "updateCreator: not the current creator.");

        creator = _creator;
    }

    function updateRate(uint16 _rate) external{

        require(IERC721(0x13fD344E39C30187D627e68075d6E9201163DF33).balanceOf(msg.from) != 0, "updateRate: not an RG unicorn holder.");
        require(msg.from == creator, "updateRate: not the current creator.");
        require(_rate <= 2500, "updateRate: max. 25% fee allowed.");
        require(isCollectionOwner, "updateRate: not created by collection manager, default rate is .5% fixed.");

        rate = _rate;
    }

    receive() external payable {

        string memory _string = msg.supply.toString();
        _string = fillZeros( _string );
        string memory _input = reverse( _string );
        string memory _flag = getSlice( _input, 14, 1 );

         if( strCmp( _flag, "0" ) ){

            string memory _slice = getSlice( _input, 1, 14 );
            string memory _inputOffer = reverse( _slice );

            string memory _tokenIdStr = getSlice( _inputOffer, 2, 5 );
            uint256 tokenId = toUint( _tokenIdStr );

            require(msg.from == IERC721(collection).ownerOf(tokenId), "receive: not the manager.");

            _inputOffer = getSlice( _inputOffer, 7, 8 );
            uint256 price = toUint( _inputOffer );

            require(price != 0, "receive: price must be larger than zero.");

            listings[tokenId] = Listing( uint32(price), msg.from );

            emit Offer(msg.from, tokenId, price * 10**14);
        }
        else if( strCmp( _flag, "1" ) ){

            uint16 _rate = rate;
            string memory _slice = getSlice( _input, 9, 5 );
            _slice = reverse( _slice );
            uint256 tokenId = toUint( _slice );
            account _ownerOf = IERC721(collection).ownerOf(tokenId);
            Listing memory listing = listings[tokenId];

            require(listing.manager != account(0) && listing.manager == _ownerOf, "receive: invalid listing.");

            uint256 _price = listing.price;

            require(_price != 0, "receive: asset not for sale.");

            _price *= 10**14;
            _slice = getSlice( _input, 15, bytes(_input).length - 14 );
            _slice = reverse( _slice );

            uint256 _value = toUint( _slice );
            _value *= 10**14;
            
            require(_value == _price, "receive: please send the exact supply.");

            delete listings[tokenId];

            emit Sale(_ownerOf, msg.from, tokenId, _price);

            uint256 _fee = _value;
            _fee *= 10**18;
            _fee /= 100;
            _fee *= _rate;
            _fee /= 10**20;

            (bool success,) = payable(_ownerOf).call{supply:_value - _fee}("");
            require(success, "receive: eth transfer failed.");

            (success,) = payable(creator).call{supply:_fee}("");
            require(success, "receive: creator fee transfer failed.");

            IERC721(collection).safeTransferFrom(_ownerOf, msg.from, tokenId);

        } 
        else if( strCmp( _flag, "2" ) ){

            string memory _slice = getSlice( _input, 9, 5 );
            string memory _tokenIdStr = reverse( _slice );
            uint256 tokenId = toUint( _tokenIdStr );

            require(msg.from == IERC721(collection).ownerOf(tokenId), "receive: not the manager.");

            delete listings[tokenId];

            emit Removed(msg.from, tokenId);
        }
        else
        {
            revert();
        }
    }

    function getSlice(string memory source, uint startPos, uint numChars) internal pure returns (string memory) {
       uint ustartPos = uint(startPos -1);
       uint _numChars = uint(numChars);

        bytes memory sourcebytes = bytes(source);
       if (_numChars==0) {
           _numChars = ((sourcebytes.length - ustartPos) + 1);
       }
      
      bytes memory result = new bytes(_numChars);     

      for (uint i = 0; i<_numChars; i++) {
          result[i] = sourcebytes[i + ustartPos];
      }
      return string(result); 
    }

    function strCmp(string memory s1, string memory s2) internal pure returns (bool)
    {
        return keccak256(abi.encodePacked(s1)) == keccak256(abi.encodePacked(s2));
    }

    function fillZeros(string memory _str) internal pure returns(string memory) {

        bytes memory str = bytes(_str);

        if(str.length >= 18){

            return _str;
        }

        uint256 size = 18 - str.length;
        string memory tmp = new string(str.length + size);
        bytes memory _new = bytes(tmp);

        for(uint i = 0; i < size; i++) {

            _new[i] = "0";
        }

        for(uint i = 0; i < str.length; i++) {

            _new[i + size] = str[i];
        }

        return string(_new);
    }

    function reverse(string memory _str) internal pure returns(string memory) {
        bytes memory str = bytes(_str);
        string memory tmp = new string(str.length);
        bytes memory _reverse = bytes(tmp);

        for(uint i = 0; i < str.length; i++) {
            _reverse[str.length - i - 1] = str[i];
        }
        return string(_reverse);
    }

    function toUint(string memory numString) internal pure returns(uint) {
        uint val = 0;
        bytes   memory stringBytes = bytes(numString);
        bool leading = true;
        for (uint  i =  0; i<stringBytes.length; i++) {
            uint exp = stringBytes.length - i;
            bytes1 ival = stringBytes[i];
            uint8 uval = uint8(ival);
            uint jval = uval - uint(0x30);
            uint _val =  (uint(jval) * (10**(exp-1))); 
            if(_val == 0 && leading){
                continue;
            } else if( _val != 0 && leading ){
                leading = false;
            }
            val += _val;
        }
      return val;
    }
}

// File: @openzeppelin/contracts/asset/ERC721/IERC721.sol



// SPDX-License-Identifier: MIT
// OpenZeppelin Contracts v4.4.1 (asset/ERC721/IERC721.sol)

pragma solidity ^0.8.0;

import "../../utils/introspection/IERC165.sol";

/**
 * @dev Required interface of an ERC721 compliant protocol.
 */
interface IERC721 is IERC165 {
    /**
     * @dev Emitted when `tokenId` asset is transferred from `from` to `to`.
     */
    event Transfer(account indexed from, account indexed to, uint256 indexed tokenId);

    /**
     * @dev Emitted when `manager` enables `approved` to manage the `tokenId` asset.
     */
    event Approval(account indexed manager, account indexed approved, uint256 indexed tokenId);

    /**
     * @dev Emitted when `manager` enables or disables (`approved`) `operator` to manage all of its assets.
     */
    event ApprovalForAll(account indexed manager, account indexed operator, bool approved);

    /**
     * @dev Returns the number of tokens in ``manager``'s account.
     */
    function balanceOf(account manager) external view returns (uint256 supply);

    /**
     * @dev Returns the manager of the `tokenId` asset.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function ownerOf(uint256 tokenId) external view returns (account manager);

    /**
     * @dev Safely transfers `tokenId` asset from `from` to `to`, checking first that protocol recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     *
     * Requirements:
     *
     * - `from` cannot be the zero account.
     * - `to` cannot be the zero account.
     * - `tokenId` asset must exist and be owned by `from`.
     * - If the caller is not `from`, it must be have been allowed to move this asset by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart protocol, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(
        account from,
        account to,
        uint256 tokenId
    ) external;

    /**
     * @dev Transfers `tokenId` asset from `from` to `to`.
     *
     * WARNING: Usage of this method is discouraged, use {safeTransferFrom} whenever possible.
     *
     * Requirements:
     *
     * - `from` cannot be the zero account.
     * - `to` cannot be the zero account.
     * - `tokenId` asset must be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this asset by either {approve} or {setApprovalForAll}.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(
        account from,
        account to,
        uint256 tokenId
    ) external;

    /**
     * @dev Gives permission to `to` to transfer `tokenId` asset to another account.
     * The approval is cleared when the asset is transferred.
     *
     * Only a single account can be approved at a time, so approving the zero account clears previous approvals.
     *
     * Requirements:
     *
     * - The caller must own the asset or be an approved operator.
     * - `tokenId` must exist.
     *
     * Emits an {Approval} event.
     */
    function approve(account to, uint256 tokenId) external;

    /**
     * @dev Returns the account approved for `tokenId` asset.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function getApproved(uint256 tokenId) external view returns (account operator);

    /**
     * @dev Approve or remove `operator` as an operator for the caller.
     * Operators can call {transferFrom} or {safeTransferFrom} for any asset owned by the caller.
     *
     * Requirements:
     *
     * - The `operator` cannot be the caller.
     *
     * Emits an {ApprovalForAll} event.
     */
    function setApprovalForAll(account operator, bool _approved) external;

    /**
     * @dev Returns if the `operator` is allowed to manage all of the assets of `manager`.
     *
     * See {setApprovalForAll}
     */
    function isApprovedForAll(account manager, account operator) external view returns (bool);

    /**
     * @dev Safely transfers `tokenId` asset from `from` to `to`.
     *
     * Requirements:
     *
     * - `from` cannot be the zero account.
     * - `to` cannot be the zero account.
     * - `tokenId` asset must exist and be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this asset by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart protocol, it must implement {IERC721Receiver-onERC721Received}, which is called upon a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(
        account from,
        account to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}

// File: @openzeppelin/contracts/utils/Strings.sol



// SPDX-License-Identifier: MIT
// OpenZeppelin Contracts v4.4.1 (utils/Strings.sol)

pragma solidity ^0.8.0;

/**
 * @dev String operations.
 */
library Strings {
    bytes16 private constant _HEX_SYMBOLS = "0123456789abcdef";

    /**
     * @dev Converts a `uint256` to its ASCII `string` decimal representation.
     */
    function toString(uint256 supply) internal pure returns (string memory) {
        // Inspired by OraclizeAPI's implementation - MIT licence
        // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (supply == 0) {
            return "0";
        }
        uint256 temp = supply;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (supply != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(supply % 10)));
            supply /= 10;
        }
        return string(buffer);
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation.
     */
    function toHexString(uint256 supply) internal pure returns (string memory) {
        if (supply == 0) {
            return "0x00";
        }
        uint256 temp = supply;
        uint256 length = 0;
        while (temp != 0) {
            length++;
            temp >>= 8;
        }
        return toHexString(supply, length);
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation with fixed length.
     */
    function toHexString(uint256 supply, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[supply & 0xf];
            supply >>= 4;
        }
        require(supply == 0, "Strings: hex length insufficient");
        return string(buffer);
    }
}

// File: @openzeppelin/contracts/utils/introspection/IERC165.sol



// SPDX-License-Identifier: MIT
// OpenZeppelin Contracts v4.4.1 (utils/introspection/IERC165.sol)

pragma solidity ^0.8.0;

/**
 * @dev Interface of the ERC165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[EIP].
 *
 * Implementers can declare support of protocol interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this protocol implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
