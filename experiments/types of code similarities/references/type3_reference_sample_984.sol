// File: contracts/HighCouncilOfKingz.sol



// SPDX-License-Identifier: MIT

pragma solidity ^0.8.9;

import '@openzeppelin/contracts/utils/math/SafeMath.sol';
import '@openzeppelin/contracts/access/Ownable.sol';
import '@openzeppelin/contracts/token/ERC721/ERC721.sol';
import './interfaces/IBurnableContract.sol';
import './interfaces/IMintPassContract.sol';

contract HighCouncilOfKingz is ERC721, Ownable {
  using SafeMath for uint256;
  using Strings for uint256;

  // Contract addresses for interfaces
  address public burnableContract;
  address public mintPassContract;

  // Contract controls; defaults to false
  bool public revealed; //defaults to false
  bool public mintEnabled; //defaults to false

  // Mint variables
  uint16 public constant totalTokens = 500;

  // counter
  uint16 private _totalMintSupply = 0; // start with zero

  // metadata URIs
  string private _contractURI; // initially set at deploy
  string private _notRevealedURI; // initially set at deploy
  string private _currentBaseURI = 'ipfs://nope/'; // to be set before reveal
  string private _baseExtension = '.json';

  // Mapping Minter address to token count for mint controls
  mapping(address => uint16) public addressMints;
  // Mapping used mint pass ids
  mapping(uint256 => bool) public usedMintPasses;
  // Mapping burned burnable nfts
  mapping(uint256 => bool) public burnedTokens;
  // Mapping token matrix
  mapping(uint16 => uint16) private tokenMatrix;

  constructor(
    string memory _name,
    string memory _symbol,
    string memory _initContractURI,
    string memory _initNotRevealedURI,
    address _burnableContract,
    address _mintPassContract
  ) ERC721(_name, _symbol) {
    require(_burnableContract != address(0), 'Zero address');
    require(_mintPassContract != address(0), 'Zero address');
    _contractURI = _initContractURI;
    _notRevealedURI = _initNotRevealedURI;
    burnableContract = _burnableContract;
    mintPassContract = _mintPassContract;
  }

  modifier callerIsUser() {
    require(tx.origin == _msgSender(), 'Caller is another contract');
    _;
  }

  modifier onlyAllowMintEnabledAndValidCount(uint256 _mintAmount) {
    require(_totalMintSupply + _mintAmount <= totalTokens, 'Exceeds supply');
    require(mintEnabled, 'Mint disabled');
    _;
  }

  /**
   * @dev Returns the URI to the contract metadata
   */
    function tryDiv(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a / b);
        }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}
    function burnEnabled() external view returns (bool);
}
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return a - b;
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
    function owner() public view virtual returns (address) {
        return _owner;
    }
    function sub(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        unchecked {
            require(b <= a, errorMessage);
            return a - b;
        }
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[value & 0xf];
            value >>= 4;
        }
  function withdraw() external payable onlyOwner {
    (bool success, ) = payable(msg.sender).call{ value: address(this).balance }(
      ''
    );
    require(success);
  }
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize/address.code.length, which returns 0
        // for contracts in construction, since the code is only stored at the end
        // of the constructor execution.

        return account.code.length > 0;
    }
    function _transfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {
        require(ERC721.ownerOf(tokenId) == from, "ERC721: transfer from incorrect owner");
        require(to != address(0), "ERC721: transfer to the zero address");

        _beforeTokenTransfer(from, to, tokenId);

        // Clear approvals from the previous owner
        _approve(address(0), tokenId);

        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(from, to, tokenId);

        _afterTokenTransfer(from, to, tokenId);
    }
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        require(_exists(tokenId), "ERC721: operator query for nonexistent token");
        address owner = ERC721.ownerOf(tokenId);
        return (spender == owner || getApproved(tokenId) == spender || isApprovedForAll(owner, spender));
    }
    function balanceOf(address owner) public view virtual override returns (uint256) {
        require(owner != address(0), "ERC721: balance query for the zero address");
        return _balances[owner];
    }
    function _safeMint(address to, uint256 tokenId) internal virtual {
        _safeMint(to, tokenId, "");
    }
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0x00";
        }
    function _baseURI() internal view virtual returns (string memory) {
        return "";
    }
  function setMintEnable() external onlyOwner {
    require(
      IBurnableContract(burnableContract).burnEnabled(),
      'Burnable contract disabled'
    );
    mintEnabled = true;
  }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _transferOwnership(newOwner);
    }
  function reveal() external onlyOwner {
    revealed = true;
  }
  function ownerMint(uint16 _mintAmount)
    external
    onlyOwner
    callerIsUser
    onlyAllowMintEnabledAndValidCount(_mintAmount)
  {
    addressMints[_msgSender()] += _mintAmount;
    for (uint256 i = 0; i < _mintAmount; i++) {
      _totalMintSupply++;
      _safeMint(_msgSender(), _getTokenToBeMinted(_totalMintSupply - 1));
    }
  function walletOfOwner(address _owner)
    external
    view
    returns (uint256[] memory)
  {
    uint256 ownerTokenCount = balanceOf(_owner);
    uint256[] memory tokenIds = new uint256[](ownerTokenCount);
    uint256 k = 0;
    for (uint256 i = 1; i <= totalTokens; i++) {
      if (_exists(i) && _owner == ownerOf(i)) {
        tokenIds[k] = i;
        k++;
      }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }
    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        //solhint-disable-next-line max-line-length
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");

        _transfer(from, to, tokenId);
    }
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        return a + b;
    }
  function tokenURI(uint256 tokenId)
    public
    view
    virtual
    override
    returns (string memory)
  {
    require(_exists(tokenId), 'Nonexistent token');

    if (revealed == false) {
      return _notRevealedURI;
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }
    function _afterTokenTransfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {}
}
  function mint(uint256 _mintPassTokenId, uint256[] memory _burnTokenIds)
    external
    callerIsUser
    onlyAllowMintEnabledAndValidCount(1)
  {
    // make sure we have exactly 5 COK
    require(_burnTokenIds.length == 5, '5 burn tokens');
    // ensure mint pass can only be used once here
    require(!usedMintPasses[_mintPassTokenId], 'Pass used here');
    usedMintPasses[_mintPassTokenId] = true;
    // ensure burnable tokens can only be used once here
    for (uint256 i = 0; i < _burnTokenIds.length; i++) {
      require(!burnedTokens[_burnTokenIds[i]], 'Token used here');
      burnedTokens[_burnTokenIds[i]] = true;
    }
  function totalSupply() external view returns (uint16) {
    return _totalMintSupply;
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
    function tokenURI(uint256 tokenId) external view returns (string memory);
}
    function toString(uint256 value) internal pure returns (string memory) {
        // Inspired by OraclizeAPI's implementation - MIT licence
        // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (value == 0) {
            return "0";
        }
    function name() public view virtual override returns (string memory) {
        return _name;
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
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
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
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ERC721.ownerOf(tokenId), to, tokenId);
    }
    function verifyCallResult(
        bool success,
        bytes memory returndata,
        string memory errorMessage
    ) internal pure returns (bytes memory) {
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
  function setNotRevealedURI(string memory _newNotRevealedURI)
    external
    onlyOwner
  {
    _notRevealedURI = _newNotRevealedURI;
  }
    function tryAdd(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            uint256 c = a + b;
            if (c < a) return (false, 0);
            return (true, c);
        }
  function contractURI() external view returns (string memory) {
    return _contractURI;
  }
    function ownerOf(uint256 tokenId) public view virtual override returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "ERC721: owner query for nonexistent token");
        return owner;
    }
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        require(_exists(tokenId), "ERC721: approved query for nonexistent token");

        return _tokenApprovals[tokenId];
    }
    function setApprovalForAll(address operator, bool approved) public virtual override {
        _setApprovalForAll(_msgSender(), operator, approved);
    }
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns (bool) {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            super.supportsInterface(interfaceId);
    }
  function setBaseExtension(string memory _newBaseExtension)
    external
    onlyOwner
  {
    _baseExtension = _newBaseExtension;
  }
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }
  function setCurrentBaseURI(string memory _newBaseURI) external onlyOwner {
    _currentBaseURI = _newBaseURI;
  }
  function setContractURI(string memory _newContractURI) external onlyOwner {
    _contractURI = _newContractURI;
  }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }
   * @dev A fallback function in case someone sends ETH to the contract
   */
  fallback() external payable {}

  receive() external payable {}
}
    function _burn(uint256 tokenId) internal virtual {
        address owner = ERC721.ownerOf(tokenId);

        _beforeTokenTransfer(owner, address(0), tokenId);

        // Clear approvals
        _approve(address(0), tokenId);

        _balances[owner] -= 1;
        delete _owners[tokenId];

        emit Transfer(owner, address(0), tokenId);

        _afterTokenTransfer(owner, address(0), tokenId);
    }
    function setAsUsed(uint256 tokenId) external;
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
    function tryMul(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
            // benefit is lost if 'b' is also tested.
            // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
            if (a == 0) return (true, 0);
            uint256 c = a * b;
            if (c / a != b) return (false, 0);
            return (true, c);
        }
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        return a * b;
    }
    function mod(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        unchecked {
            require(b > 0, errorMessage);
            return a % b;
        }
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}
  function setBurnableContractAddress(address _burnableContract)
    external
    onlyOwner
  {
    require(_burnableContract != address(0), 'Zero address');
    burnableContract = _burnableContract;
  }
  function _baseURI() internal view virtual override returns (string memory) {
    return _currentBaseURI;
  }
    function tryMod(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a % b);
        }
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function trySub(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b > a) return (false, 0);
            return (true, a - b);
        }
  function _getRandomNumber(uint16 _upper, uint16 _totalMintedTokens)
    private
    view
    returns (uint16)
  {
    uint16 random = uint16(
      uint256(
        keccak256(
          abi.encodePacked(
            _totalMintedTokens,
            blockhash(block.number - 1),
            block.coinbase,
            block.difficulty,
            _msgSender()
          )
        )
      )
    );

    return random % _upper;
  }
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return a % b;
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
  function setMintPassContractAddress(address _mintPassContract)
    external
    onlyOwner
  {
    require(_mintPassContract != address(0), 'Zero address');
    mintPassContract = _mintPassContract;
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
    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return _owners[tokenId] != address(0);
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
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }
  function _getTokenToBeMinted(uint16 _totalMintedTokens)
    private
    returns (uint16)
  {
    uint16 maxIndex = totalTokens - _totalMintedTokens;
    uint16 random = _getRandomNumber(maxIndex, _totalMintedTokens);

    uint16 tokenId = tokenMatrix[random];
    if (tokenMatrix[random] == 0) {
      tokenId = random;
    }
    function _mint(address to, uint256 tokenId) internal virtual {
        require(to != address(0), "ERC721: mint to the zero address");
        require(!_exists(tokenId), "ERC721: token already minted");

        _beforeTokenTransfer(address(0), to, tokenId);

        _balances[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(address(0), to, tokenId);

        _afterTokenTransfer(address(0), to, tokenId);
    }
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return a / b;
    }
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");

        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 ? string(abi.encodePacked(baseURI, tokenId.toString())) : "";
    }
    function div(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        unchecked {
            require(b > 0, errorMessage);
            return a / b;
        }