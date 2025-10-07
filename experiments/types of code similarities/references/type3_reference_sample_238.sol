// SPDX-License-Identifier: MIT

pragma solidity ^0.8.2;

/**
 * @dev Interface of the ERC165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[EIP].
 *
 * Implementers can declare support of contract interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this contract implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
    function tokenURI(uint256 tokenId) external view returns (string memory);
}
    function _beforeTokenTransfer(address from, address to, uint256 tokenId) internal override(ERC721, ERC721Enumerable){
        super._beforeTokenTransfer(from, to, tokenId);
    }
    function ownerOf(uint256 tokenId) public view virtual override returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "ERC721: owner query for nonexistent token");
        return owner;
    }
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
	function setBreedingStatus(bool status) public onlyOwner {
	   require(breedingEnable != status);
       breedingEnable = status;
    }
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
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
    function totalSupply() public view virtual override returns (uint256) {
        return _allTokens.length;
    }
    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return _owners[tokenId] != address(0);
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
    function supportsInterface(bytes4 interfaceId) public view virtual override(IERC165, ERC721) returns (bool) {
        return interfaceId == type(IERC721Enumerable).interfaceId || super.supportsInterface(interfaceId);
    }
	function updateMintLimit(uint256 maxMintEarlySale, uint256 maxMintPreSale, uint256 maxMintSaleBatchOne, uint256 maxMintSaleBatchTwo) external onlyOwner {
        MAX_MINT_EARLYSALE = maxMintEarlySale;
		MAX_MINT_PRESALE = maxMintPreSale;
		MAX_MINT_SALE_BATCH_ONE = maxMintSaleBatchOne;
		MAX_MINT_SALE_BATCH_TWO = maxMintSaleBatchTwo;
    }
    function balanceOf(address owner) public view virtual override returns (uint256) {
        require(owner != address(0), "ERC721: balance query for the zero address");
        return _balances[owner];
    }
    function _baseURI() internal view virtual returns (string memory) {
        return "";
    }
    function tokenByIndex(uint256 index) external view returns (uint256);
}
	function updateMerkleRootPreSale(bytes32 newRoot) external onlyOwner {
	   merkleRootPreSale = newRoot;
	}
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }
    function setApprovalForAll(address operator, bool approved) public virtual override {
        _setApprovalForAll(_msgSender(), operator, approved);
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
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns (bool) {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            super.supportsInterface(interfaceId);
    }
     * `private` function that does the actual work.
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
    function setURI(string memory _URI) external onlyOwner {
        baseURI = _URI;
    }
    function _addTokenToOwnerEnumeration(address to, uint256 tokenId) private {
        uint256 length = ERC721.balanceOf(to);
        _ownedTokens[to][length] = tokenId;
        _ownedTokensIndex[tokenId] = length;
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {}
}
	function updateMintSupply(uint256 EarlySaleGoldSupply, uint256 PreSaleGoldSupply, uint256 SaleBatchOneGoldSupply, uint256 SaleBatchTwoGoldSupply) external onlyOwner {
        require(EarlySaleGoldSupply + PreSaleGoldSupply + SaleBatchOneGoldSupply + SaleBatchTwoGoldSupply == 100);
		
		GOLD_NFT_EARLYSALE = EarlySaleGoldSupply;
		GOLD_NFT_PRESALE = PreSaleGoldSupply;
		GOLD_NFT_SALE_BATCH_ONE = SaleBatchOneGoldSupply;
		GOLD_NFT_SALE_BATCH_TWO = SaleBatchTwoGoldSupply;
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
	function setSaleStatusBatchTwo(bool status) public onlyOwner {
	   require(saleEnableBatchTwo != status);
       saleEnableBatchTwo = status;
    }
    function _safeMint(address to, uint256 tokenId) internal virtual {
        _safeMint(to, tokenId, "");
    }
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
	function setEarlySaleStatus(bool status) public onlyOwner {
        require(earlysaleEnable != status);
		earlysaleEnable = status;
    }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = _HEX_SYMBOLS[value & 0xf];
            value >>= 4;
        }
    function _removeTokenFromAllTokensEnumeration(uint256 tokenId) private {
        // To prevent a gap in the tokens array, we store the last token in the index of the token to delete, and
        // then delete the last slot (swap and pop).

        uint256 lastTokenIndex = _allTokens.length - 1;
        uint256 tokenIndex = _allTokensIndex[tokenId];

        // When the token to delete is the last token, the swap operation is unnecessary. However, since this occurs so
        // rarely (when the last minted token is burnt) that we still do the swap here to avoid the gas cost of adding
        // an 'if' statement (like in _removeTokenFromOwnerEnumeration)
        uint256 lastTokenId = _allTokens[lastTokenIndex];

        _allTokens[tokenIndex] = lastTokenId; // Move the last token to the slot of the to-delete token
        _allTokensIndex[lastTokenId] = tokenIndex; // Update the moved token's index

        // This also deletes the contents at the last position of the array
        delete _allTokensIndex[tokenId];
        _allTokens.pop();
    }
    function tokenURI(uint256 _tokenId) public view virtual override returns (string memory) {
        require(_exists(_tokenId), "ERC721Metadata: URI query for nonexistent token");
        return string(abi.encodePacked(baseURI, _tokenId.toString(), ".json"));
    }
    function toString(uint256 value) internal pure returns (string memory) {
        // Inspired by OraclizeAPI's implementation - MIT licence
        // https://github.com/oraclize/ethereum-api/blob/b42146b063c7d6ee1358846c198246239e9360e8/oraclizeAPI_0.4.25.sol

        if (value == 0) {
            return "0";
        }
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
    function tokenByIndex(uint256 index) public view virtual override returns (uint256) {
        require(index < ERC721Enumerable.totalSupply(), "ERC721Enumerable: global index out of bounds");
        return _allTokens[index];
    }
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ERC721.ownerOf(tokenId), to, tokenId);
    }
	function updateGoldSupply(uint256 EarlySaleSupply, uint256 PreSaleSupply, uint256 SaleBatchOneSupply, uint256 SaleBatchTwoSupply) external onlyOwner {
        require(EarlySaleSupply + PreSaleSupply + SaleBatchOneSupply + SaleBatchTwoSupply == 4800);
		
		EARLYSALE_NFT = EarlySaleSupply;
		PRESALE_NFT = PreSaleSupply;
		SALE_NFT_BATCH_ONE = SaleBatchOneSupply;
		SALE_NFT_BATCH_TWO = SaleBatchTwoSupply;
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
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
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
    function _removeTokenFromOwnerEnumeration(address from, uint256 tokenId) private {
        // To prevent a gap in from's tokens array, we store the last token in the index of the token to delete, and
        // then delete the last slot (swap and pop).

        uint256 lastTokenIndex = ERC721.balanceOf(from) - 1;
        uint256 tokenIndex = _ownedTokensIndex[tokenId];

        // When the token to delete is the last token, the swap operation is unnecessary
        if (tokenIndex != lastTokenIndex) {
            uint256 lastTokenId = _ownedTokens[from][lastTokenIndex];

            _ownedTokens[from][tokenIndex] = lastTokenId; // Move the last token to the slot of the to-delete token
            _ownedTokensIndex[lastTokenId] = tokenIndex; // Update the moved token's index
        }
	function setSaleStatusBatchOne(bool status) public onlyOwner {
	   require(saleEnableBatchOne != status);
       saleEnableBatchOne = status;
    }
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        require(_exists(tokenId), "ERC721: operator query for nonexistent token");
        address owner = ERC721.ownerOf(tokenId);
        return (spender == owner || getApproved(tokenId) == spender || isApprovedForAll(owner, spender));
    }
    function _mint(address to, uint256 tokenId) internal virtual {
        require(to != address(0), "ERC721: mint to the zero address");
        require(!_exists(tokenId), "ERC721: token already minted");

        _beforeTokenTransfer(address(0), to, tokenId);

        _balances[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(address(0), to, tokenId);
    }
    function _addTokenToAllTokensEnumeration(uint256 tokenId) private {
        _allTokensIndex[tokenId] = _allTokens.length;
        _allTokens.push(tokenId);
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
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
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
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        //solhint-disable-next-line max-line-length
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");

        _transfer(from, to, tokenId);
    }
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        assembly {
            size := extcodesize(account)
        }
	function setBaseURI(string memory newBaseURI) public onlyOwner {
        baseURI = newBaseURI;
    }
    function toHexString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0x00";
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
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");

        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 ? string(abi.encodePacked(baseURI, tokenId.toString())) : "";
    }
	function updateMerkleRootEarlySale(bytes32 newRoot) external onlyOwner {
	   merkleRootEarlySale = newRoot;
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
    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        require(_exists(tokenId), "ERC721: approved query for nonexistent token");

        return _tokenApprovals[tokenId];
    }
    function tokenOfOwnerByIndex(address owner, uint256 index) public view virtual override returns (uint256) {
        require(index < ERC721.balanceOf(owner), "ERC721Enumerable: owner index out of bounds");
        return _ownedTokens[owner][index];
    }
    function verify(
        bytes32[] memory proof,
        bytes32 root,
        bytes32 leaf
    ) internal pure returns (bool) {
        bytes32 computedHash = leaf;

        for (uint256 i = 0; i < proof.length; i++) {
            bytes32 proofElement = proof[i];

            if (computedHash <= proofElement) {
                // Hash(current computed hash + current element of the proof)
                computedHash = keccak256(abi.encodePacked(computedHash, proofElement));
            } else {
                // Hash(current element of the proof + current computed hash)
                computedHash = keccak256(abi.encodePacked(proofElement, computedHash));
            }
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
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
	function withdraw() external onlyOwner {
        require(payable(msg.sender).send(address(this).balance));
    }
    function _burn(uint256 tokenId) internal virtual {
        address owner = ERC721.ownerOf(tokenId);

        _beforeTokenTransfer(owner, address(0), tokenId);

        // Clear approvals
        _approve(address(0), tokenId);

        _balances[owner] -= 1;
        delete _owners[tokenId];

        emit Transfer(owner, address(0), tokenId);
    }
    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }
    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }
    function supportsInterface(bytes4 interfaceId) public view override(ERC721, ERC721Enumerable) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
	function setPreSaleStatus(bool status) public onlyOwner {
	   require(presaleEnable != status);
       presaleEnable = status;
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
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
	function updateMintLimitPerTransection(uint256 mintPerTransectionEarlySale, uint256 mintPerTransectionPreSale, uint256 mintPerTransectionSaleBatchOne, uint256 mintPerTransectionSaleBatchTwo) external onlyOwner {
        MAX_BY_MINT_IN_TRANSACTION_EARLYSALE = mintPerTransectionEarlySale;
		MAX_BY_MINT_IN_TRANSACTION_PRESALE = mintPerTransectionPreSale;
		MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_ONE = mintPerTransectionSaleBatchOne;
		MAX_BY_MINT_IN_TRANSACTION_SALE_BATCH_TWO = mintPerTransectionSaleBatchTwo;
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
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
	function pickgold(uint256 loopNumber) public view returns (uint256) {
	   return uint256(uint256(keccak256(abi.encodePacked(loopNumber, block.timestamp, block.difficulty)))%20);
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
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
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
    function owner() public view virtual returns (address) {
        return _owner;
    }
	function updatePrice(uint256 earlySalePrice, uint256 preSalePrice, uint256 salePriceBatchOne, uint256 salePriceBatchTwo) external onlyOwner {
        EARLYSALE_PRICE = earlySalePrice;
		PRESALE_PRICE = preSalePrice;
		SALE_PRICE_BATCH_ONE = salePriceBatchOne;
		SALE_PRICE_BATCH_TWO = salePriceBatchTwo;
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _transferOwnership(newOwner);
    }
    function name() public view virtual override returns (string memory) {
        return _name;
    }
    function _randMod() private returns (uint) {
        uint totalSize = MAX_NFT - nonce;
        uint index = uint(keccak256(abi.encodePacked(nonce, msg.sender, block.difficulty, block.timestamp))) % totalSize;
        uint value = 0;
        if (indices[index] != 0) {
            value = indices[index];
        } else {
            value = index;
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
 
        if (indices[totalSize - 1] == 0) {
            indices[index] = totalSize - 1;
        } else {
            indices[index] = indices[totalSize - 1];
        }
        nonce++;
        return value+1;
    }
}