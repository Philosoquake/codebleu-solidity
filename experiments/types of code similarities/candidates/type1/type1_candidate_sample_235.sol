pragma solidity ^0.8.0;
library Strings {
    bytes16 private constant _HEX_SYMBOLS = "0123456789abcdef";
    function toString(uint256 value) internal pure returns (string memory) {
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
pragma solidity ^0.8.0;
library Address {
    function isContract(address account) internal view returns (bool) {
        uint256 size;
        assembly {
            size := extcodesize(account)
        }
        return size > 0;
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        require(isContract(target), "Address: call to non-contract");
        (bool success, bytes memory returndata) = target.call{value: value}(data);
        return verifyCallResult(success, returndata, errorMessage);
    }
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }
    function functionStaticCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-contract");
        (bool success, bytes memory returndata) = target.staticcall(data);
        return verifyCallResult(success, returndata, errorMessage);
    }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }
    function functionDelegateCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        require(isContract(target), "Address: delegate call to non-contract");
        (bool success, bytes memory returndata) = target.delegatecall(data);
        return verifyCallResult(success, returndata, errorMessage);
    }
    function verifyCallResult(
        bool success,
        bytes memory returndata,
        string memory errorMessage
    ) internal pure returns (bytes memory) {
        if (success) {
            return returndata;
        } else {
            if (returndata.length > 0) {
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
pragma solidity ^0.8.0;
interface IERC721Receiver {
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}
pragma solidity ^0.8.0;
abstract contract ReentrancyGuard {
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;
    uint256 private _status;
    constructor() {
        _status = _NOT_ENTERED;
    }
    modifier nonReentrant() {
        require(_status != _ENTERED, "ReentrancyGuard: reentrant call");
        _status = _ENTERED;
        _;
        _status = _NOT_ENTERED;
    }
}
pragma solidity ^0.8.0;
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}
pragma solidity ^0.8.0;
abstract contract Ownable is Context {
    address private _owner;
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    constructor() {
        _setOwner(_msgSender());
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(address(0));
    }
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
pragma solidity ^0.8.0;
interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
pragma solidity ^0.8.0;
abstract contract ERC165 is IERC165 {
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
}
pragma solidity ^0.8.0;
interface IERC721 is IERC165 {
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    function balanceOf(address owner) external view returns (uint256 balance);
    function ownerOf(uint256 tokenId) external view returns (address owner);
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;
    function approve(address to, uint256 tokenId) external;
    function getApproved(uint256 tokenId) external view returns (address operator);
    function setApprovalForAll(address operator, bool _approved) external;
    function isApprovedForAll(address owner, address operator) external view returns (bool);
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}
pragma solidity ^0.8.0;
interface IERC721Metadata is IERC721 {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function tokenURI(uint256 tokenId) external view returns (string memory);
}
pragma solidity ^0.8.0;
contract ERC721 is Context, ERC165, IERC721, IERC721Metadata {
    using Address for address;
    using Strings for uint256;
    string private _name;
    string private _symbol;
    mapping(uint256 => address) private _owners;
    mapping(address => uint256) private _balances;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;
    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns (bool) {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            super.supportsInterface(interfaceId);
    }
    function balanceOf(address owner) public view virtual override returns (uint256) {
        require(owner != address(0), "ERC721: balance query for the zero address");
        return _balances[owner];
    }
    function ownerOf(uint256 tokenId) public view virtual override returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "ERC721: owner query for nonexistent token");
        return owner;
    }
    function name() public view virtual override returns (string memory) {
        return _name;
    }
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");
        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 ? string(abi.encodePacked(baseURI, tokenId.toString())) : "";
    }
    function _baseURI() internal view virtual returns (string memory) {
        return "";
    }
    function approve(address to, uint256 tokenId) public virtual override {
        address owner = ERC721.ownerOf(tokenId);
        require(to != owner, "ERC721: approval to current owner");
        require(
            _msgSender() == owner || isApprovedForAll(owner, _msgSender()),
            "ERC721: approve caller is not owner nor approved for all"
        );
        _approve(to, tokenId);
    }
    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        require(_exists(tokenId), "ERC721: approved query for nonexistent token");
        return _tokenApprovals[tokenId];
    }
    function setApprovalForAll(address operator, bool approved) public virtual override {
        require(operator != _msgSender(), "ERC721: approve to caller");
        _operatorApprovals[_msgSender()][operator] = approved;
        emit ApprovalForAll(_msgSender(), operator, approved);
    }
    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");
        _transfer(from, to, tokenId);
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) public virtual override {
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");
        _safeTransfer(from, to, tokenId, _data);
    }
    function _safeTransfer(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) internal virtual {
        _transfer(from, to, tokenId);
        require(_checkOnERC721Received(from, to, tokenId, _data), "ERC721: transfer to non ERC721Receiver implementer");
    }
    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return _owners[tokenId] != address(0);
    }
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        require(_exists(tokenId), "ERC721: operator query for nonexistent token");
        address owner = ERC721.ownerOf(tokenId);
        return (spender == owner || getApproved(tokenId) == spender || isApprovedForAll(owner, spender));
    }
    function _safeMint(address to, uint256 tokenId) internal virtual {
        _safeMint(to, tokenId, "");
    }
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
    function _mint(address to, uint256 tokenId) internal virtual {
        require(to != address(0), "ERC721: mint to the zero address");
        require(!_exists(tokenId), "ERC721: token already minted");
        _beforeTokenTransfer(address(0), to, tokenId);
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(address(0), to, tokenId);
    }
    function _burn(uint256 tokenId) internal virtual {
        address owner = ERC721.ownerOf(tokenId);
        _beforeTokenTransfer(owner, address(0), tokenId);
        _approve(address(0), tokenId);
        _balances[owner] -= 1;
        delete _owners[tokenId];
        emit Transfer(owner, address(0), tokenId);
    }
    function _transfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {
        require(ERC721.ownerOf(tokenId) == from, "ERC721: transfer of token that is not own");
        require(to != address(0), "ERC721: transfer to the zero address");
        _beforeTokenTransfer(from, to, tokenId);
        _approve(address(0), tokenId);
        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
    }
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ERC721.ownerOf(tokenId), to, tokenId);
    }
    function _checkOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) private returns (bool) {
        if (to.isContract()) {
            try IERC721Receiver(to).onERC721Received(_msgSender(), from, tokenId, _data) returns (bytes4 retval) {
                return retval == IERC721Receiver.onERC721Received.selector;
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
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {}
}
pragma solidity ^0.8.0;
interface IERC721Enumerable is IERC721 {
    function totalSupply() external view returns (uint256);
    function tokenOfOwnerByIndex(address owner, uint256 index) external view returns (uint256 tokenId);
    function tokenByIndex(uint256 index) external view returns (uint256);
}
pragma solidity ^0.8.0;
abstract contract ERC721Enumerable is ERC721, IERC721Enumerable {
    mapping(address => mapping(uint256 => uint256)) private _ownedTokens;
    mapping(uint256 => uint256) private _ownedTokensIndex;
    uint256[] private _allTokens;
    mapping(uint256 => uint256) private _allTokensIndex;
    function supportsInterface(bytes4 interfaceId) public view virtual override(IERC165, ERC721) returns (bool) {
        return interfaceId == type(IERC721Enumerable).interfaceId || super.supportsInterface(interfaceId);
    }
    function tokenOfOwnerByIndex(address owner, uint256 index) public view virtual override returns (uint256) {
        require(index < ERC721.balanceOf(owner), "ERC721Enumerable: owner index out of bounds");
        return _ownedTokens[owner][index];
    }
    function totalSupply() public view virtual override returns (uint256) {
        return _allTokens.length;
    }
    function tokenByIndex(uint256 index) public view virtual override returns (uint256) {
        require(index < ERC721Enumerable.totalSupply(), "ERC721Enumerable: global index out of bounds");
        return _allTokens[index];
    }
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
    function _addTokenToOwnerEnumeration(address to, uint256 tokenId) private {
        uint256 length = ERC721.balanceOf(to);
        _ownedTokens[to][length] = tokenId;
        _ownedTokensIndex[tokenId] = length;
    }
    function _addTokenToAllTokensEnumeration(uint256 tokenId) private {
        _allTokensIndex[tokenId] = _allTokens.length;
        _allTokens.push(tokenId);
    }
    function _removeTokenFromOwnerEnumeration(address from, uint256 tokenId) private {
        uint256 lastTokenIndex = ERC721.balanceOf(from) - 1;
        uint256 tokenIndex = _ownedTokensIndex[tokenId];
        if (tokenIndex != lastTokenIndex) {
            uint256 lastTokenId = _ownedTokens[from][lastTokenIndex];
            _ownedTokens[from][tokenIndex] = lastTokenId;
            _ownedTokensIndex[lastTokenId] = tokenIndex;
        }
        delete _ownedTokensIndex[tokenId];
        delete _ownedTokens[from][lastTokenIndex];
    }
    function _removeTokenFromAllTokensEnumeration(uint256 tokenId) private {
        uint256 lastTokenIndex = _allTokens.length - 1;
        uint256 tokenIndex = _allTokensIndex[tokenId];
        uint256 lastTokenId = _allTokens[lastTokenIndex];
        _allTokens[tokenIndex] = lastTokenId;
        _allTokensIndex[lastTokenId] = tokenIndex;
        delete _allTokensIndex[tokenId];
        _allTokens.pop();
    }
}
pragma solidity 0.8.7;
interface IAlohaAlphaValidation {
    function balanceOf(address owner) external view returns (uint256 balance);
}
contract Holidaze is ERC721Enumerable, Ownable, ReentrancyGuard {
    using Strings for uint256;
    struct AddressMintCount{
        uint256 mintCount;
        bool approved;
    }
    struct TokenUrlState{
        uint256 holidazeUrlKey;
        bool locked;
    }
    struct HolidazeUrlName{
        string baseUrl;
        string holidayName;
    }
    uint256 public constant MAX_SUPPLY = 10000;
    uint256 public constant MAX_PER_PURCHASE = 20;
    uint256 public constant SALE_PRICE = 0.025 ether;
    uint256 public constant RESERVE_QTY = 450;
    uint256 public constant MAX_ALOHA_ALPHA_ADDRESS_QTY = 2;
    bool public publicMintActive = false;
    bool public alohaAlphaMintActive = false;
    bool public lockingAllowed = false; 
    bool public contractLockedForever = false;
    string public provenanceHash;
    address private constant _founder = 0x737dc5b854f6ff99df8e86f6206e68F6708e70a8;
    address private constant _dev = 0x86190c50d1dD3Eeb2Ab1dbb8E7195F2195AF321f;
    address private constant _artist = 0xaF030d8B42f4a046203305fBa46C175Ae25bc443;
    uint256 private constant _totalShares = 10000;
    bool private _adminsSet = false;
    uint256 private _qtyReserved = 0;
    uint256 private _currentHolidazeUrlKey = 0;
    IAlohaAlphaValidation private _alohaAlphaInstance;
    address[3] private _shareholders = [_founder, _dev, _artist];
    address[2] private _admins;
    mapping(address => uint256) private _shares;
    mapping(address => AddressMintCount) private _approvedAlohaAlphaHolders;
    mapping(uint256 => TokenUrlState) private _lockedTokenUrls;
    mapping(uint256 => HolidazeUrlName) private _holidazeUrls;
    event Mint(address indexed recipient, uint256 indexed tokenId);
    event HolidazeUrlAdded(uint256 urlKey, string tokenUrl, address addedBy);
    event Locked(address locker, uint256 indexed tokenId, uint256 urlKey);
    event Unlocked(address unlocker, uint256 indexed tokenId, uint256 previousUrlKey, uint256 urlKey);
    constructor(string memory name, string memory symbol) ERC721(name, symbol) {
        require(bytes(name).length > 0 && bytes(symbol).length > 0, "Name and Symbol");
        _shares[_founder] = 1650;
        _shares[_dev] = 1650;
        _shares[_artist] = 1650;
    }
    function mint(uint256 qty) external payable nonReentrant {
        require(publicMintActive, "Minting is not active");
        require(qty > 0, "Quantity cannot be zero");
        require(
            qty <= MAX_PER_PURCHASE,
            "Exceeds per-order limit"
        );
        require(msg.value == (SALE_PRICE * qty), "Incorrect payment amount");
        internalMint(_msgSender(), qty);
    }
    function alohaAlphaMint(uint256 qty) external onlyAlohaAlphaHolder {
        require(alohaAlphaMintActive, "Aloha Alpha minting is not active");
        require(_approvedAlohaAlphaHolders[_msgSender()].approved, "Aloha Alpha holder not approved");
        require(qty > 0, "Quantity cannot be zero");
        require(_approvedAlohaAlphaHolders[_msgSender()].mintCount + qty <= MAX_ALOHA_ALPHA_ADDRESS_QTY, "Aloha Alpha mints already claimed");
        _approvedAlohaAlphaHolders[_msgSender()].mintCount+=qty;
        internalMint(_msgSender(), qty);
    }
    function internalMint(address recipient, uint256 qty) private {
        require(qty > 0, "Quantity cannot be zero");
        require((totalSupply() + qty + RESERVE_QTY) <= MAX_SUPPLY, "Exceeds total supply");
        require(_currentHolidazeUrlKey > 0, "No urls set");
        for (uint256 i = 0; i < qty; i++) {
            uint256 tokenId = totalSupply() + 1;
            _safeMint(recipient, tokenId);
            TokenUrlState memory tokenUrlState = TokenUrlState(_currentHolidazeUrlKey, true);
            _lockedTokenUrls[tokenId] = tokenUrlState;
            emit Locked(_msgSender(), tokenId, tokenUrlState.holidazeUrlKey);
            emit Mint(recipient, tokenId);
        }
    }
    function distributeFromReserve(uint256 qty, address recipient) external nonReentrant onlyOwner {
        require(
            (totalSupply() + qty + RESERVE_QTY) <= MAX_SUPPLY,
            "Exceeds total supply"
        );
        require(
            _qtyReserved + qty <= RESERVE_QTY,
            "Exceed reserve quantity"
        );
        for (uint256 i = 0; i < qty; i++) {
            _qtyReserved++;
            internalMint(recipient, 1);
        }
    }
    function lockTokenHolidazeUrl(uint256 tokenId) external validTokenOwner(tokenId) notLocked {
        require(lockingAllowed, 'Locking not currently allowed');
        require(_lockedTokenUrls[tokenId].locked == false, "Token already locked");
        TokenUrlState memory tokenUrlState = TokenUrlState(_currentHolidazeUrlKey, true);
        _lockedTokenUrls[tokenId] = tokenUrlState;
        emit Locked(_msgSender(), tokenId, _currentHolidazeUrlKey);
    }
    function unlockTokenHolidazeUrl(uint256 tokenId) external validTokenOwner(tokenId) notLocked {
        require(lockingAllowed, 'Unlocking not currently allowed');
        require(_lockedTokenUrls[tokenId].locked == true, "Token already unlocked");
        uint256 previousUrlKey = _lockedTokenUrls[tokenId].holidazeUrlKey;
        _lockedTokenUrls[tokenId] = TokenUrlState(0, false);
        emit Unlocked(_msgSender(), tokenId, previousUrlKey, _currentHolidazeUrlKey);
    }
    function addHolidazeUrl(string calldata url, string calldata name) external onlyOwnerOrAdmin notLocked {
        require(bytes(url).length > 0, "Invalid url");
        require(bytes(name).length > 0, "Invalid name");
        _currentHolidazeUrlKey++;
        _holidazeUrls[_currentHolidazeUrlKey] = HolidazeUrlName(url, name);
        emit HolidazeUrlAdded(_currentHolidazeUrlKey, url, _msgSender());
    }
    function setLockingState(bool allowed) external onlyOwnerOrAdmin notLocked {
        lockingAllowed = allowed;
    }
    function addAlohaAlpha(address[] calldata aaAddresses) external onlyOwnerOrAdmin notLocked {
        for (uint256 i = 0; i < aaAddresses.length; i++) {
            if(!isApprovedAlohaAlpha(aaAddresses[i])){
                _approvedAlohaAlphaHolders[aaAddresses[i]] = AddressMintCount(0, true);
            }
        }
    }
    function removeAlohaAlpha(address[] calldata aaAddresses) external onlyOwnerOrAdmin {
        for (uint256 i = 0; i < aaAddresses.length; i++) {
            if(isApprovedAlohaAlpha(aaAddresses[i])){
                _approvedAlohaAlphaHolders[aaAddresses[i]].approved = false;
            }
        }
    }
    function alohaAlphaMintsClaimed(address aaAddress) public view returns(uint256){
        return _approvedAlohaAlphaHolders[aaAddress].mintCount;
    }
    function isApprovedAlohaAlpha(address aaAddress) public view returns (bool) {
        return _approvedAlohaAlphaHolders[aaAddress].approved;
    }
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        require(_exists(tokenId), "Token does not exist");
        TokenUrlState memory urlState = _lockedTokenUrls[tokenId];
        string memory url;
        bool firstRevealUrlSet = _currentHolidazeUrlKey > 1;
        if(!firstRevealUrlSet){
            url = _holidazeUrls[1].baseUrl;
        }
        else if(urlState.locked && urlState.holidazeUrlKey == 1){
            url = _holidazeUrls[2].baseUrl;
        }
        else if(urlState.locked && urlState.holidazeUrlKey > 1){
            url = _holidazeUrls[urlState.holidazeUrlKey].baseUrl;
        }
        else{
            url = _holidazeUrls[_currentHolidazeUrlKey].baseUrl;
        }
        return string(abi.encodePacked(url, "/", tokenId.toString(), ".json"));
    }
    function getTokenUrlState(uint256 tokenId) public view returns (TokenUrlState memory){
        require(_exists(tokenId), "Token does not exist");
        return _lockedTokenUrls[tokenId];
    }
    function setAdmins(address[2] calldata adminAddresses) external onlyOwner {
        for (uint256 i = 0; i < adminAddresses.length; i++) {
            address admin = adminAddresses[i];
            require(admin != address(0), "Nope, that's not a good idea");
            _admins[i] = admin;
        }
        _adminsSet = true;
    }
    function setAlohaAlphaInstance(address instanceAddress) external onlyOwner notLocked {
        _alohaAlphaInstance = IAlohaAlphaValidation(instanceAddress);
    }
    function cashOut() external onlyOwner nonReentrant {
        require(address(this).balance > 0, "Insufficient balance");
        uint256 originalAmt = address(this).balance;
        uint256 balance = originalAmt;
        for (uint256 i = 0; i < _shareholders.length; i++) {
            address payee = _shareholders[i];
            uint256 payeeShares = _shares[payee];
            uint256 paymentAmount = (originalAmt * payeeShares) / _totalShares;
            balance -= paymentAmount;
            payable(payee).transfer(paymentAmount);
        }
        payable(_msgSender()).transfer(balance);
    }
    function setActive(bool active) public onlyOwnerOrAdmin {
        if(active) {
            require(_currentHolidazeUrlKey > 0, "No Holidaze urls exist");
        }
        publicMintActive = active;
    }
    function setAlohaAlphaMintActive(bool active) public onlyOwnerOrAdmin {
        if(active) {
            require(_currentHolidazeUrlKey > 0, "No Holidaze urls exist");
        }
        require(address(_alohaAlphaInstance) != address(0), 'Aloha Alpha instance not set');
        alohaAlphaMintActive = active;
    }
    function setProvenanceHash(string memory provenance) public onlyOwner notLocked {
        provenanceHash = provenance;
    }
    function getMaxHolidazeUrlKey() external view onlyOwnerOrAdmin returns(uint256) {
        return _currentHolidazeUrlKey;
    }
    function getHolidazeUrl(uint256 key) external view onlyOwnerOrAdmin returns(HolidazeUrlName memory) {
        return _holidazeUrls[key];
    }
    function tokensOfOwner(address owner) external view returns (uint256[] memory) {
        uint256 tokenCount = balanceOf(owner);
        if (tokenCount == 0) {
            return new uint256[](0);
        } else {
            uint256[] memory result = new uint256[](tokenCount);
            uint256 index;
            for (index =0; index < tokenCount; index++) {
                result[index] = tokenOfOwnerByIndex(owner, index);
            }
            return result;
        }
    }
    function lockContractForever() public onlyOwner notLocked {
        require(_currentHolidazeUrlKey > 1, "Nope, no locking before reveal!");
        contractLockedForever = true;
    }
    modifier onlyOwnerOrAdmin() {
        require(
            _msgSender() == owner() ||
                (_adminsSet &&
                    (_msgSender() == _admins[0] || _msgSender() == _admins[1])),
            "Caller is not the owner or an admin"
        );
        _;
    }
    modifier validTokenOwner(uint256 tokenId){
        require(_exists(tokenId), "The specified tokenId does not exist");
        require(_msgSender() == ownerOf(tokenId), "This can only be performed by the token owner");
        _;
    }
    modifier onlyAlohaAlphaHolder() {
        require(_alohaAlphaInstance.balanceOf(_msgSender()) > 0, "Not an Aloha Alpha holder");
        _;
    }
    modifier notLocked() {
        require(!contractLockedForever, "Contract locked, forever!");
        _;
    }
}