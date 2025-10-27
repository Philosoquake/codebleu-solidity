pragma solidity ^0.8.2;
interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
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
interface IERC721Enumerable is IERC721 {
    function totalSupply() external view returns (uint256);
    function tokenOfOwnerByIndex(address owner, uint256 index) external view returns (uint256 tokenId);
    function tokenByIndex(uint256 index) external view returns (uint256);
}
abstract contract ERC165 is IERC165 {
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
}
interface IERC721Metadata is IERC721 {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function tokenURI(uint256 tokenId) external view returns (string memory);
}
interface IERC721Receiver {
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}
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
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}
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
abstract contract Ownable is Context {
    address private _owner;
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    constructor() {
        _transferOwnership(_msgSender());
    }
    function owner() public view virtual returns (address) {
        return _owner;
    }
    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _transferOwnership(newOwner);
    }
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}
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
        _setApprovalForAll(_msgSender(), operator, approved);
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
    function _setApprovalForAll(
        address owner,
        address operator,
        bool approved
    ) internal virtual {
        require(owner != operator, "ERC721: approve to caller");
        _operatorApprovals[owner][operator] = approved;
        emit ApprovalForAll(owner, operator, approved);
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
library MerkleProof {
    function verify(
        bytes32[] memory proof,
        bytes32 root,
        bytes32 leaf
    ) internal pure returns (bool) {
        bytes32 computedHash = leaf;
        for (uint256 i = 0; i < proof.length; i++) {
            bytes32 proofElement = proof[i];
            if (computedHash <= proofElement) {
                computedHash = keccak256(abi.encodePacked(computedHash, proofElement));
            } else {
                computedHash = keccak256(abi.encodePacked(proofElement, computedHash));
            }
        }
        return computedHash == root;
    }
}
contract MetaBogans is ERC721, Ownable, ERC721Enumerable, ReentrancyGuard {
    using Strings for uint256;
	uint256 public GIVEAWAY_NFT = 100;
	uint256 public RESERVED_NFT = 100;
	uint256 public EARLYSALE_NFT = 600;
	uint256 public PRESALE_NFT = 1400;
	uint256 public SALE_NFT_BATCH_ONE = 1400;
	uint256 public SALE_NFT_BATCH_TWO = 1400;
	uint256 public BREEDING_NFT = 1600;
	uint256 public GOLD_NFT_EARLYSALE = 25;
	uint256 public GOLD_NFT_PRESALE = 25;
	uint256 public GOLD_NFT_SALE_BATCH_ONE = 25;
	uint256 public GOLD_NFT_SALE_BATCH_TWO = 25;
	uint256 public MAX_MINT_EARLYSALE = 3;
	uint256 public MAX_MINT_PRESALE = 2;
	uint256 public MAX_MINT_SALE_BATCH_ONE = 3;
	uint256 public MAX_MINT_SALE_BATCH_TWO = 3;
	uint256 public MAX_BY_MINT_IN_TRANSACTION_EARLYSALE = 3;
	uint256 public MAX_BY_MINT_IN_TRANSACTION_PRESALE = 2;
	uint256 public MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_ONE = 3;
	uint256 public MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_TWO = 3;
	uint256 public EARLYSALE_PRICE = 1 * 10**17;
	uint256 public PRESALE_PRICE = 12 * 10**16;
	uint256 public SALE_PRICE_BATCH_ONE = 13 * 10**16;
	uint256 public SALE_PRICE_BATCH_TWO = 15 * 10**16;
	uint256 public GIVEAWAY_MINTED;
	uint256 public RESERVED_MINTED;
	uint256 public EARLYSALE_MINTED;
	uint256 public PRESALE_MINTED;
	uint256 public SALE_MINTED_BATCH_ONE;
	uint256 public SALE_MINTED_BATCH_TWO;
	bool public earlysaleEnable = false;
    bool public presaleEnable = false;
	bool public saleEnableBatchOne = false;
	bool public saleEnableBatchTwo = false;
	bool public breedingEnable = false;
	uint256[] public goldNFT;
	bytes32 public merkleRootEarlySale;
	bytes32 public merkleRootPreSale;
    string private baseURI;
	struct User {
	    uint256 earlySaleMint;
		uint256 preSaleMint;
		uint256 saleMintBatchOne;
		uint256 saleMintBatchTwo;
    }
	mapping (address => User) public users;
	mapping (uint256 => bool) public isGold;
    constructor() ERC721('MetaBogans', 'MB') {}
	function mintGiveawayNFT(address _to, uint256 _count) public onlyOwner{
        require(
            GIVEAWAY_MINTED + _count <= GIVEAWAY_NFT, 
            "max limit reached"
        );
		for (uint256 i = 0; i < _count; i++) {
		     uint256 tokenId = _randMod();
            _safeMint(_to, tokenId);
			GIVEAWAY_MINTED++;
        }
    }
	function mintReservedNFT(uint256 _count) public onlyOwner{
        require(
            RESERVED_MINTED + _count <= RESERVED_NFT, 
            "max limit reached"
        );
		for (uint256 i = 0; i < _count; i++) {
		     uint256 tokenId = _randMod();
            _safeMint(msg.sender, tokenId);
			RESERVED_MINTED++;
			goldNFT.push(tokenId);
			isGold[tokenId] = true;
        }
    }
	function mintEarlySaleNFT(uint256 _count, bytes32[] calldata merkleProof) public payable{
		bytes32 node = keccak256(abi.encodePacked(msg.sender));
		require(
			earlysaleEnable, 
			"Early sale is not enable"
		);
		require(
			EARLYSALE_MINTED + _count <= EARLYSALE_NFT, 
			"Exceeds max limit"
		);
		require(
			MerkleProof.verify(merkleProof, merkleRootEarlySale, node), 
			"MerkleDistributor: Invalid proof."
		);
		require(
			users[msg.sender].earlySaleMint + _count <= MAX_MINT_EARLYSALE,
			"Exceeds max mint limit per wallet"
		);
		require(
			_count <= MAX_BY_MINT_IN_TRANSACTION_EARLYSALE,
			"Exceeds max mint limit per tnx"
		);
		require(
			msg.value >= EARLYSALE_PRICE * _count,
			"Value below price"
		);
		for (uint256 i = 0; i < _count; i++) {
			uint256 tokenId = _randMod();
			_safeMint(msg.sender, tokenId);
			EARLYSALE_MINTED++;
			if(GOLD_NFT_EARLYSALE > 0)
			{
			   if((EARLYSALE_NFT - EARLYSALE_MINTED) <= GOLD_NFT_EARLYSALE)
			   {
			       goldNFT.push(tokenId);
				   GOLD_NFT_EARLYSALE--;
				   isGold[tokenId] = true;
			   }
			   else
			   {
			      uint256 goldNumber = pickgold(i);
			      if(goldNumber==1 || goldNumber==10 || goldNumber==15)
				  {
				      goldNFT.push(tokenId);
					  GOLD_NFT_EARLYSALE--;
					  isGold[tokenId] = true;
				  }
			   }
			}
		}
		users[msg.sender].earlySaleMint +=  _count;
	}
	function mintPreSaleNFT(uint256 _count, bytes32[] calldata merkleProof) public payable{
		bytes32 node = keccak256(abi.encodePacked(msg.sender));
		require(
			presaleEnable, 
			"Pre-sale is not enable"
		);
		require(
			PRESALE_MINTED + _count <= PRESALE_NFT, 
			"Exceeds max limit"
		);
		require(
			MerkleProof.verify(merkleProof, merkleRootPreSale, node), 
			"MerkleDistributor: Invalid proof."
		);
		require(
			users[msg.sender].preSaleMint + _count <= MAX_MINT_PRESALE,
			"Exceeds max mint limit per wallet"
		);
		require(
			_count <= MAX_BY_MINT_IN_TRANSACTION_PRESALE,
			"Exceeds max mint limit per tnx"
		);
		require(
			msg.value >= PRESALE_PRICE * _count,
			"Value below price"
		);
		for (uint256 i = 0; i < _count; i++) {
			uint256 tokenId = _randMod();
			_safeMint(msg.sender, tokenId);
			PRESALE_MINTED++;
			if(GOLD_NFT_PRESALE > 0)
			{
			   if((PRESALE_NFT - PRESALE_MINTED) <= GOLD_NFT_PRESALE)
			   {
			       goldNFT.push(tokenId);
				   GOLD_NFT_PRESALE--;
				   isGold[tokenId] = true;
			   }
			   else
			   {
			      uint256 goldNumber = pickgold(i);
			      if(goldNumber==14)
				  {
				      goldNFT.push(tokenId);
					  GOLD_NFT_PRESALE--;
					  isGold[tokenId] = true;
				  }
			   }
			}
		}
		users[msg.sender].preSaleMint += _count;
	}
	function mintSaleNFTBatchOne(uint256 _count) public payable{
		require(
			saleEnableBatchOne, 
			"Sale is not enable"
		);
		require(
			SALE_MINTED_BATCH_ONE + _count <= SALE_NFT_BATCH_ONE, 
			"Exceeds max limit"
		);
		require(
			users[msg.sender].saleMintBatchOne + _count <= MAX_MINT_SALE_BATCH_ONE,
			"Exceeds max mint limit per wallet"
		);
		require(
			_count <= MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_ONE,
			"Exceeds max mint limit per tnx"
		);
		require(
			msg.value >= SALE_PRICE_BATCH_ONE * _count,
			"Value below price"
		);
		for (uint256 i = 0; i < _count; i++) {
			uint256 tokenId = _randMod();
			_safeMint(msg.sender, tokenId);
			SALE_MINTED_BATCH_ONE++;
			if(GOLD_NFT_SALE_BATCH_ONE > 0)
			{
			   if((SALE_NFT_BATCH_ONE - SALE_MINTED_BATCH_ONE) <= GOLD_NFT_SALE_BATCH_ONE)
			   {
			       goldNFT.push(tokenId);
				   GOLD_NFT_SALE_BATCH_ONE--;
				   isGold[tokenId] = true;
			   }
			   else
			   {
			      uint256 goldNumber = pickgold(i);
			      if(goldNumber==10)
				  {
				      goldNFT.push(tokenId);
					  GOLD_NFT_SALE_BATCH_ONE--;
					  isGold[tokenId] = true;
				  }
			   }
			}
		}
		users[msg.sender].saleMintBatchOne += _count;
	}
	function mintSaleNFTBatchTwo(uint256 _count) public payable {
		require(
			saleEnableBatchTwo, 
			"Sale is not enable"
		);
		require(
			SALE_MINTED_BATCH_TWO + _count <= SALE_NFT_BATCH_TWO, 
			"Exceeds max limit"
		);
		require(
			users[msg.sender].saleMintBatchTwo + _count <= MAX_MINT_SALE_BATCH_TWO,
			"Exceeds max mint limit per wallet"
		);
		require(
			_count <= MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_TWO,
			"Exceeds max mint limit per tnx"
		);
		require(
			msg.value >= SALE_PRICE_BATCH_TWO * _count,
			"Value below price"
		);
		for (uint256 i = 0; i < _count; i++) {
			uint256 tokenId = _randMod();
			_safeMint(msg.sender, tokenId);
			SALE_MINTED_BATCH_TWO++;
			if(GOLD_NFT_SALE_BATCH_TWO > 0)
			{
			   if((SALE_NFT_BATCH_TWO - SALE_MINTED_BATCH_TWO) <= GOLD_NFT_SALE_BATCH_TWO)
			   {
			       goldNFT.push(tokenId);
				   GOLD_NFT_SALE_BATCH_TWO--;
				   isGold[tokenId] = true;
			   }
			   else
			   {
			      uint256 goldNumber = pickgold(i);
			      if(goldNumber==1)
				  {
				      goldNFT.push(tokenId);
					  GOLD_NFT_SALE_BATCH_TWO--;
					  isGold[tokenId] = true;
				  }
			   }
			}
		}
		users[msg.sender].saleMintBatchTwo += _count;
	}
	function mintBreedingNFT(uint256 NFTOne, uint256 NFTTwo, uint256 NFTThree) public{
	    require(
			breedingEnable, 
			"Breeding is not enable"
		);
		require(
			!isGold[NFTOne] && !isGold[NFTTwo] && !isGold[NFTThree], 
			"Gold NFT can't Burn"
		);
		require(
			ownerOf(NFTOne) == msg.sender && ownerOf(NFTTwo) == msg.sender && ownerOf(NFTThree) == msg.sender, 
			"Invalid NFT"
		);
		_burn(NFTOne);
		_burn(NFTTwo);
		_burn(NFTThree);
		uint256 tokenId = _randMod();
		_safeMint(msg.sender, tokenId);
		 goldNFT.push(tokenId);
	    isGold[tokenId] = true;
	}
	function pickgold(uint256 loopNumber) public view returns (uint256) {
	   return uint256(uint256(keccak256(abi.encodePacked(loopNumber, block.timestamp, block.difficulty)))%20);
	}
    function _beforeTokenTransfer(address from, address to, uint256 tokenId) internal override(ERC721, ERC721Enumerable){
        super._beforeTokenTransfer(from, to, tokenId);
    }
    function supportsInterface(bytes4 interfaceId) public view override(ERC721, ERC721Enumerable) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
    function tokenURI(uint256 _tokenId) public view virtual override returns (string memory) {
        require(_exists(_tokenId), "ERC721Metadata: URI query for nonexistent token");
        return string(abi.encodePacked(baseURI, _tokenId.toString(), ".json"));
    }
    function setURI(string memory _URI) external onlyOwner {
        baseURI = _URI;
    }
	function withdraw() external onlyOwner {
        require(payable(msg.sender).send(address(this).balance));
    }
	function setBaseURI(string memory newBaseURI) public onlyOwner {
        baseURI = newBaseURI;
    }
	function updatePrice(uint256 earlySalePrice, uint256 preSalePrice, uint256 salePriceBatchOne, uint256 salePriceBatchTwo) external onlyOwner {
        EARLYSALE_PRICE = earlySalePrice;
		PRESALE_PRICE = preSalePrice;
		SALE_PRICE_BATCH_ONE = salePriceBatchOne;
		SALE_PRICE_BATCH_TWO = salePriceBatchTwo;
    }
	function setEarlySaleStatus(bool status) public onlyOwner {
        require(earlysaleEnable != status);
		earlysaleEnable = status;
    }
	function setPreSaleStatus(bool status) public onlyOwner {
	   require(presaleEnable != status);
       presaleEnable = status;
    }
	function setSaleStatusBatchOne(bool status) public onlyOwner {
	   require(saleEnableBatchOne != status);
       saleEnableBatchOne = status;
    }
	function setSaleStatusBatchTwo(bool status) public onlyOwner {
	   require(saleEnableBatchTwo != status);
       saleEnableBatchTwo = status;
    }
	function setBreedingStatus(bool status) public onlyOwner {
	   require(breedingEnable != status);
       breedingEnable = status;
    }
	function updateMintLimit(uint256 maxMintEarlySale, uint256 maxMintPreSale, uint256 maxMintSaleBatchOne, uint256 maxMintSaleBatchTwo) external onlyOwner {
        MAX_MINT_EARLYSALE = maxMintEarlySale;
		MAX_MINT_PRESALE = maxMintPreSale;
		MAX_MINT_SALE_BATCH_ONE = maxMintSaleBatchOne;
		MAX_MINT_SALE_BATCH_TWO = maxMintSaleBatchTwo;
    }
	function updateMintLimitPerTransection(uint256 mintPerTransectionEarlySale, uint256 mintPerTransectionPreSale, uint256 mintPerTransectionSaleBatchOne, uint256 mintPerTransectionSaleBatchTwo) external onlyOwner {
        MAX_BY_MINT_IN_TRANSACTION_EARLYSALE = mintPerTransectionEarlySale;
		MAX_BY_MINT_IN_TRANSACTION_PRESALE = mintPerTransectionPreSale;
		MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_ONE = mintPerTransectionSaleBatchOne;
		MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_TWO = mintPerTransectionSaleBatchTwo;
    }
	function updateMerkleRootEarlySale(bytes32 newRoot) external onlyOwner {
	   merkleRootEarlySale = newRoot;
	}
	function updateMerkleRootPreSale(bytes32 newRoot) external onlyOwner {
	   merkleRootPreSale = newRoot;
	}
	function updateGoldSupply(uint256 EarlySaleSupply, uint256 PreSaleSupply, uint256 SaleBatchOneSupply, uint256 SaleBatchTwoSupply) external onlyOwner {
        require(EarlySaleSupply + PreSaleSupply + SaleBatchOneSupply + SaleBatchTwoSupply == 4800);
		EARLYSALE_NFT = EarlySaleSupply;
		PRESALE_NFT = PreSaleSupply;
		SALE_NFT_BATCH_ONE = SaleBatchOneSupply;
		SALE_NFT_BATCH_TWO = SaleBatchTwoSupply;
    }
	function updateMintSupply(uint256 EarlySaleGoldSupply, uint256 PreSaleGoldSupply, uint256 SaleBatchOneGoldSupply, uint256 SaleBatchTwoGoldSupply) external onlyOwner {
        require(EarlySaleGoldSupply + PreSaleGoldSupply + SaleBatchOneGoldSupply + SaleBatchTwoGoldSupply == 100);
		GOLD_NFT_EARLYSALE = EarlySaleGoldSupply;
		GOLD_NFT_PRESALE = PreSaleGoldSupply;
		GOLD_NFT_SALE_BATCH_ONE = SaleBatchOneGoldSupply;
		GOLD_NFT_SALE_BATCH_TWO = SaleBatchTwoGoldSupply;
    }
    uint256 constant private MAX_NFT = 6600;
	uint[MAX_NFT] public indices;
    uint nonce;
    function _randMod() private returns (uint) {
        uint totalSize = MAX_NFT - nonce;
        uint index = uint(keccak256(abi.encodePacked(nonce, msg.sender, block.difficulty, block.timestamp))) % totalSize;
        uint value = 0;
        if (indices[index] != 0) {
            value = indices[index];
        } else {
            value = index;
        }
        if (indices[totalSize - 1] == 0) {
            indices[index] = totalSize - 1;
        } else {
            indices[index] = indices[totalSize - 1];
        }
        nonce++;
        return value+1;
    }
}