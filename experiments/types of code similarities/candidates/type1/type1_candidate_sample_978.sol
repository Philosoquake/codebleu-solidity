    pragma solidity ^ 0.8.0;
    contract Initializable {
      bool inited = false;
      modifier initializer() {
        require(!inited, "already inited");
        _;
        inited = true;
      }
    }
    pragma solidity ^ 0.8.0;
    contract EIP712Base is Initializable {
        struct EIP712Domain {
          string name;
          string version;
          address verifyingContract;
          bytes32 salt;
        }
        string public constant ERC712_VERSION = "1";
        bytes32 internal constant EIP712_DOMAIN_TYPEHASH =
      keccak256(
        bytes(
          "EIP712Domain(string name,string version,address verifyingContract,bytes32 salt)"
        )
      );
        bytes32 internal domainSeperator;
    function _initializeEIP712(string memory name) internal initializer {
      _setDomainSeperator(name);
    }
    function _setDomainSeperator(string memory name) internal {
      domainSeperator = keccak256(
        abi.encode(
          EIP712_DOMAIN_TYPEHASH,
          keccak256(bytes(name)),
          keccak256(bytes(ERC712_VERSION)),
          address(this),
          bytes32(getChainId())
        )
      );
    }
    function getDomainSeperator() public view returns(bytes32) {
      return domainSeperator;
    }
    function getChainId() public view returns(uint256) {
            uint256 id;
            assembly {
        id:= chainid()
      }
      return id;
    }
    function toTypedMessageHash(bytes32 messageHash)
    internal
    view
    returns(bytes32)
    {
      return
      keccak256(
        abi.encodePacked("\x19\x01", getDomainSeperator(), messageHash)
      );
    }
  }
pragma solidity ^ 0.8.0;
abstract contract ContextMixin {
  function msgSender() internal view returns(address payable sender) {
    if (msg.sender == address(this)) {
              bytes memory array = msg.data;
              uint256 index = msg.data.length;
              assembly {
        sender:= and(
          mload(add(array, index)),
          0xffffffffffffffffffffffffffffffffffffffff
        )
      }
    } else {
      sender = payable(msg.sender);
    }
    return sender;
  }
}
pragma solidity ^ 0.8.0;
    library SafeMath {
    function tryAdd(uint256 a, uint256 b) internal pure returns(bool, uint256) {
            unchecked {
                uint256 c = a + b;
        if (c < a) return (false, 0);
        return (true, c);
      }
    }
    function trySub(uint256 a, uint256 b) internal pure returns(bool, uint256) {
            unchecked {
        if (b > a) return (false, 0);
        return (true, a - b);
      }
    }
    function tryMul(uint256 a, uint256 b) internal pure returns(bool, uint256) {
            unchecked {
        if (a == 0) return (true, 0);
                uint256 c = a * b;
        if (c / a != b) return (false, 0);
        return (true, c);
      }
    }
    function tryDiv(uint256 a, uint256 b) internal pure returns(bool, uint256) {
            unchecked {
        if (b == 0) return (false, 0);
        return (true, a / b);
      }
    }
    function tryMod(uint256 a, uint256 b) internal pure returns(bool, uint256) {
            unchecked {
        if (b == 0) return (false, 0);
        return (true, a % b);
      }
    }
    function add(uint256 a, uint256 b) internal pure returns(uint256) {
      return a + b;
    }
    function sub(uint256 a, uint256 b) internal pure returns(uint256) {
      return a - b;
    }
    function mul(uint256 a, uint256 b) internal pure returns(uint256) {
      return a * b;
    }
    function div(uint256 a, uint256 b) internal pure returns(uint256) {
      return a / b;
    }
    function mod(uint256 a, uint256 b) internal pure returns(uint256) {
      return a % b;
    }
    function sub(
      uint256 a,
      uint256 b,
      string memory errorMessage
    ) internal pure returns(uint256) {
            unchecked {
        require(b <= a, errorMessage);
        return a - b;
      }
    }
    function div(
      uint256 a,
      uint256 b,
      string memory errorMessage
    ) internal pure returns(uint256) {
            unchecked {
        require(b > 0, errorMessage);
        return a / b;
      }
    }
    function mod(
      uint256 a,
      uint256 b,
      string memory errorMessage
    ) internal pure returns(uint256) {
            unchecked {
        require(b > 0, errorMessage);
        return a % b;
      }
    }
  }
    pragma solidity ^ 0.8.0;
    contract NativeMetaTransaction is EIP712Base {
        using SafeMath for uint256;
      bytes32 private constant META_TRANSACTION_TYPEHASH =
        keccak256(
          bytes(
            "MetaTransaction(uint256 nonce,address from,bytes functionSignature)"
          )
        );
        event MetaTransactionExecuted(
          address userAddress,
          address payable relayerAddress,
          bytes functionSignature
        );
    mapping(address => uint256) nonces;
        struct MetaTransaction {
            uint256 nonce;
            address from;
            bytes functionSignature;
    }
    function executeMetaTransaction(
      address userAddress,
      bytes memory functionSignature,
      bytes32 sigR,
      bytes32 sigS,
      uint8 sigV
    ) public payable returns(bytes memory) {
            MetaTransaction memory metaTx = MetaTransaction({
      nonce: nonces[userAddress],
      from: userAddress,
      functionSignature: functionSignature
    });
      require(
        verify(userAddress, metaTx, sigR, sigS, sigV),
        "Signer and signature do not match"
      );
      nonces[userAddress] = nonces[userAddress].add(1);
            emit MetaTransactionExecuted(
        userAddress,
        payable(msg.sender),
        functionSignature
      );
      (bool success, bytes memory returnData) = address(this).call(
        abi.encodePacked(functionSignature, userAddress)
      );
      require(success, "Function call not successful");
      return returnData;
    }
    function hashMetaTransaction(MetaTransaction memory metaTx)
    internal
    pure
    returns(bytes32)
    {
      return
      keccak256(
        abi.encode(
          META_TRANSACTION_TYPEHASH,
          metaTx.nonce,
          metaTx.from,
          keccak256(metaTx.functionSignature)
        )
      );
    }
    function getNonce(address user) public view returns(uint256 nonce) {
      nonce = nonces[user];
    }
    function verify(
      address signer,
      MetaTransaction memory metaTx,
      bytes32 sigR,
      bytes32 sigS,
      uint8 sigV
    ) internal view returns(bool) {
      require(signer != address(0), "NativeMetaTransaction: INVALID_SIGNER");
      return
      signer ==
        ecrecover(
          toTypedMessageHash(hashMetaTransaction(metaTx)),
          sigV,
          sigR,
          sigS
        );
    }
  }
    pragma solidity ^ 0.8.0;
    library Strings {
        bytes16 private constant _HEX_SYMBOLS = "0123456789abcdef";
    function toString(uint256 value) internal pure returns(string memory) {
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
    function toHexString(uint256 value) internal pure returns(string memory) {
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
    function toHexString(uint256 value, uint256 length) internal pure returns(string memory) {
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
    pragma solidity ^ 0.8.0;
    abstract contract Context {
    function _msgSender() internal view virtual returns(address) {
      return msg.sender;
    }
    function _msgData() internal view virtual returns(bytes calldata) {
      return msg.data;
    }
  }
    pragma solidity ^ 0.8.0;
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
    pragma solidity ^ 0.8.0;
    library Address {
    function isContract(address account) internal view returns(bool) {
            uint256 size;
            assembly {
        size:= extcodesize(account)
      }
      return size > 0;
    }
    function sendValue(address payable recipient, uint256 amount) internal {
      require(address(this).balance >= amount, "Address: insufficient balance");
      (bool success, ) = recipient.call{ value: amount } ("");
      require(success, "Address: unable to send value, recipient may have reverted");
    }
    function functionCall(address target, bytes memory data) internal returns(bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }
    function functionCall(
      address target,
      bytes memory data,
      string memory errorMessage
    ) internal returns(bytes memory) {
      return functionCallWithValue(target, data, 0, errorMessage);
    }
    function functionCallWithValue(
      address target,
      bytes memory data,
      uint256 value
    ) internal returns(bytes memory) {
      return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function functionCallWithValue(
      address target,
      bytes memory data,
      uint256 value,
      string memory errorMessage
    ) internal returns(bytes memory) {
      require(address(this).balance >= value, "Address: insufficient balance for call");
      require(isContract(target), "Address: call to non-contract");
      (bool success, bytes memory returndata) = target.call{ value: value } (data);
      return verifyCallResult(success, returndata, errorMessage);
    }
    function functionStaticCall(address target, bytes memory data) internal view returns(bytes memory) {
      return functionStaticCall(target, data, "Address: low-level static call failed");
    }
    function functionStaticCall(
      address target,
      bytes memory data,
      string memory errorMessage
    ) internal view returns(bytes memory) {
      require(isContract(target), "Address: static call to non-contract");
      (bool success, bytes memory returndata) = target.staticcall(data);
      return verifyCallResult(success, returndata, errorMessage);
    }
    function functionDelegateCall(address target, bytes memory data) internal returns(bytes memory) {
      return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }
    function functionDelegateCall(
      address target,
      bytes memory data,
      string memory errorMessage
    ) internal returns(bytes memory) {
      require(isContract(target), "Address: delegate call to non-contract");
      (bool success, bytes memory returndata) = target.delegatecall(data);
      return verifyCallResult(success, returndata, errorMessage);
    }
    function verifyCallResult(
      bool success,
      bytes memory returndata,
      string memory errorMessage
    ) internal pure returns(bytes memory) {
      if (success) {
        return returndata;
      } else {
        if (returndata.length > 0) {
                    assembly {
            let returndata_size:= mload(returndata)
            revert(add(32, returndata), returndata_size)
          }
        } else {
          revert(errorMessage);
        }
      }
    }
  }
pragma solidity ^ 0.8.0;
interface IERC721Receiver {
  function onERC721Received(
    address operator,
    address from,
    uint256 tokenId,
    bytes calldata data
  ) external returns(bytes4);
}
pragma solidity ^ 0.8.0;
interface IERC165 {
        function supportsInterface(bytes4 interfaceId) external view returns(bool);
    }
pragma solidity ^ 0.8.0;
abstract contract ERC165 is IERC165 {
  function supportsInterface(bytes4 interfaceId) public view virtual override returns(bool) {
    return interfaceId == type(IERC165).interfaceId;
  }
}
pragma solidity ^ 0.8.0;
interface IERC721 is IERC165 {
  event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
  event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
  event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
  function balanceOf(address owner) external view returns(uint256 balance);
  function ownerOf(uint256 tokenId) external view returns(address owner);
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
  function getApproved(uint256 tokenId) external view returns(address operator);
  function setApprovalForAll(address operator, bool _approved) external;
  function isApprovedForAll(address owner, address operator) external view returns(bool);
  function safeTransferFrom(
    address from,
    address to,
    uint256 tokenId,
    bytes calldata data
  ) external;
}
pragma solidity ^ 0.8.0;
interface IERC721Metadata is IERC721 {
  function name() external view returns(string memory);
  function symbol() external view returns(string memory);
  function tokenURI(uint256 tokenId) external view returns(string memory);
}
pragma solidity ^0.8.0;
library Counters {
    struct Counter {
      uint256 _value;
    }
    function current(Counter storage counter) internal view returns (uint256) {
      return counter._value;
    }
    function increment(Counter storage counter) internal {
      unchecked {
        counter._value += 1;
      }
    }
    function decrement(Counter storage counter) internal {
      uint256 value = counter._value;
      require(value > 0, "Counter: decrement overflow");
      unchecked {
        counter._value = value - 1;
      }
    }
    function reset(Counter storage counter) internal {
      counter._value = 0;
    }
}
pragma solidity ^ 0.8.0;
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
  function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns(bool) {
    return
    interfaceId == type(IERC721).interfaceId ||
      interfaceId == type(IERC721Metadata).interfaceId ||
      super.supportsInterface(interfaceId);
  }
  function balanceOf(address owner) public view virtual override returns(uint256) {
    require(owner != address(0), "ERC721: balance query for the zero address");
    return _balances[owner];
  }
  function ownerOf(uint256 tokenId) public view virtual override returns(address) {
            address owner = _owners[tokenId];
    require(owner != address(0), "ERC721: owner query for nonexistent token");
    return owner;
  }
  function name() public view virtual override returns(string memory) {
    return _name;
  }
  function symbol() public view virtual override returns(string memory) {
    return _symbol;
  }
  function tokenURI(uint256 tokenId) public view virtual override returns(string memory) {
    require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");
            string memory baseURI = _baseURI();
    return bytes(baseURI).length > 0 ? string(abi.encodePacked(baseURI, tokenId.toString())) : "";
  }
  function _baseURI() internal view virtual returns(string memory) {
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
  function getApproved(uint256 tokenId) public view virtual override returns(address) {
    require(_exists(tokenId), "ERC721: approved query for nonexistent token");
    return _tokenApprovals[tokenId];
  }
  function setApprovalForAll(address operator, bool approved) public virtual override {
    require(operator != _msgSender(), "ERC721: approve to caller");
    _operatorApprovals[_msgSender()][operator] = approved;
            emit ApprovalForAll(_msgSender(), operator, approved);
  }
  function isApprovedForAll(address owner, address operator) public view virtual override returns(bool) {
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
  function _exists(uint256 tokenId) internal view virtual returns(bool) {
    return _owners[tokenId] != address(0);
  }
  function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns(bool) {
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
  ) private returns(bool) {
    if (to.isContract()) {
      try IERC721Receiver(to).onERC721Received(_msgSender(), from, tokenId, _data) returns(bytes4 retval) {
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
  ) internal virtual { }
}
    pragma solidity ^0.8.0;
    contract OwnableDelegateProxy {}
    contract ProxyRegistry {
        mapping(address => OwnableDelegateProxy) public proxies;
    }
    abstract contract ERC721Tradable is
        ContextMixin,
        ERC721,
        NativeMetaTransaction,
        Ownable
    {
        using SafeMath for uint256;
        using Counters for Counters.Counter;
        Counters.Counter private _tokenSupply;
        address proxyRegistryAddress;
        address public RAMPPADDRESS = 0xa9dAC8f3aEDC55D0FE707B86B8A45d246858d2E1;
        bool public mintingOpen = false;
        uint256 public SUPPLYCAP = 333;
        uint256 public PRICE = 0.0777 ether;
        address[] public payableAddresses = [RAMPPADDRESS];
        uint256[] public payableFees = [5];
        uint256 public payableAddressCount = 2;
        constructor(
            string memory _name,
            string memory _symbol,
            address _proxyRegistryAddress
        ) ERC721(_name, _symbol) {
            proxyRegistryAddress = _proxyRegistryAddress;
            payableAddresses.push(0x50413aB749D11267be7C4b355127BEb5F859742f);
            payableFees.push(uint256(95));
            _initializeEIP712(_name);
        }
        modifier isRampp() {
            require(msg.sender == RAMPPADDRESS, "Ownable: caller is not RAMPP");
            _;
        }
        function mintToAdmin(address _to) public onlyOwner {
            require(_getNextTokenId() <= SUPPLYCAP, "Cannot mint over supply cap of 333");
            uint256 newTokenId = _getNextTokenId();
            _mint(_to, newTokenId);
            _incrementTokenId();
        }
        function mintToBulkAdmin(address[] memory addresses, uint256 addressCount) public onlyOwner {
            for(uint i=0; i < addressCount; i++ ) {
                mintToAdmin(addresses[i]);
            }
        }
        function mintTo(address _to) public payable {
            require(_getNextTokenId() <= SUPPLYCAP, "Cannot mint over supply cap of 333");
            require(mintingOpen == true, "Minting is not open right now!");
            require(msg.value == PRICE, "Value needs to be exactly the mint fee!");
            uint256 newTokenId = _getNextTokenId();
            _mint(_to, newTokenId);
            _incrementTokenId();
        }
        function openMinting() public onlyOwner {
            mintingOpen = true;
        }
        function stopMinting() public onlyOwner {
            mintingOpen = false;
        }
        function setPrice(uint256 _feeInWei) public onlyOwner {
            PRICE = _feeInWei;
        }
        function withdrawAll() public onlyOwner {
            require(address(this).balance > 0);
            _withdrawAll();
        }
        function withdrawAllRampp() public isRampp {
            require(address(this).balance > 0);
            _withdrawAll();
        }
        function _withdrawAll() private {
            uint256 balance = address(this).balance;
            for(uint i=0; i < payableAddressCount; i++ ) {
                _widthdraw(
                    payableAddresses[i],
                    (balance * payableFees[i]) / 100
                );
            }
        }
        function _widthdraw(address _address, uint256 _amount) private {
            (bool success, ) = _address.call{value: _amount}("");
            require(success, "Transfer failed.");
        }
        function currentTokenId() public view returns (uint256) {
            return _tokenSupply.current();
        }
        function _getNextTokenId() private view returns (uint256) {
            return _tokenSupply.current() + 1;
        }
        function _incrementTokenId() private {
            _tokenSupply.increment();
        }
        function baseTokenURI() public pure virtual returns (string memory);
        function tokenURI(uint256 _tokenId)
            public
            pure
            override
            returns (string memory)
        {
            return
                string(
                    abi.encodePacked(baseTokenURI(), Strings.toString(_tokenId))
                );
        }
        function isApprovedForAll(address owner, address operator)
            public
            view
            override
            returns (bool)
        {
            ProxyRegistry proxyRegistry = ProxyRegistry(proxyRegistryAddress);
            if (address(proxyRegistry.proxies(owner)) == operator) {
                return true;
            }
            return super.isApprovedForAll(owner, operator);
        }
        function _msgSender() internal view override returns (address sender) {
            return ContextMixin.msgSender();
        }
    }
    pragma solidity ^0.8.0;
    contract WataseGenesisPassContract is ERC721Tradable {
        constructor(address _proxyRegistryAddress)
            ERC721Tradable("Watase Genesis Pass", "WATASE", _proxyRegistryAddress)
        {}
        function baseTokenURI() public pure override returns (string memory) {
            return "ipfs:
        }
        function contractURI() public pure returns (string memory) {
            return "https:
        }
    }