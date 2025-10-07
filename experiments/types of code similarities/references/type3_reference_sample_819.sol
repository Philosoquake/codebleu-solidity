// File: contracts/nfts/TwoBitHoney.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "../utils/Bearable.sol";
import "../utils/TwoBitHoneyErrors.sol";

/// @title Honey Processor: Phase 1
contract TwoBitHoney is Bearable, ERC1155, Ownable {
    /*
                             .:..                                                     
                            .=++=-::-++=.                                                 
                          .*=          .+*                                                
                         :#.             :#                                               
                         %.               =+                                              
                         @                .#                                              
                 ==:     %.               -+  :=+===:                                     
                 +==#-   -#               %=++:     -*-                                   
             :+++=   %:   ++             ##-          *-                                  
             :+. :%: +*    =*          .#-            .#                                  
                  -% *=     :#:       =*.             =+                                  
                 .=%=*+=-     +*.   -*-             :*=                                   
                ++.     :*++*==%@*+#=         .:-=++-                                     
               =* .:     :@@#  #@@@=-@@@#+#@*=-:.                                         
               =*.-.:    =@@=  @@@@  @@@+ -@@#:                                           
                *=      .@@%  *@@@= -@@@- *@@+++                                          
                 :+=====#@*  +@@@*  %@@% .@@@..@+                                         
                         +*-%@@@+  #@@@: %@@+ +@@*-                                       
                          .+@@%: .#@@@: #@@* +@#=--                                       
                             =+++@@@%..#@@#=*+:    .-*#+:                                 
                                :-+*==**+=-.    :+*+-  .=**-                              
                                            .=**=.         -*#+:                          
                                         :+*+:                .=**:                       
                                         **                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *#                      **                       
                                          -**=:              .=**-.                       
                                     -+**#=: :=**-        -+*+:                           
                                 .=**-.   :+**-  -**+:.=**-.                              
                              -**+:           -**=. .=+:                                  
                           -#*-                  :+#=                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           =%-.                   -#*                                     
                             -+*+:            .=**=. .:                                   
                                .=**=.     -+*+:  :+*+=**=.                               
                                    -*#+=#*=. .=*#=.     :*#+:                            
                                       :-  :+*+-            :+**-                         
                                         =#=.                   -#+                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         *+                      +*                       
                                         -#+:                  :=#=                       
                                      .-+- .=**=.           -**=:                         
                                   :+*+-.=**=. :+#+:    :+**-                             
                               .=**=.       :+#+: .=****=.                                
                            -+*+:              .=**-                                      
                           +#.                     *#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           +*                      =#                                     
                           :+*+:                .=**-                                     
                              .=**=.         -+*+:                                        
                                  :+*+:  .=**-.                                           
                                     .=**+:                                               
    */

    /// @dev Counter for total minted honey token
    uint256 private _totalSupply;

    /// @dev Address of the cubs contract, for burning
    address private _cubsContract;

    /// @dev Marks when drop of honey is complete (and there will be no more)
    bool private _honeyFrozen;

    /// Let's the world know whether the base URI has changed
    event SetBaseURI(string indexed _baseURI);

    /// Let OpenSea know that the uri is now frozen
    event PermanentURI(string _value, uint256 indexed _id);

    /// Creates a new instance of the TwoBitHoney contract, with the address of the TwoBitBears contract and a baseURI for metadata
    constructor(address twoBitBears, string memory baseURI) Bearable(twoBitBears) ERC1155(baseURI) {
        _totalSupply = 0;
        _honeyFrozen = false;
    }

    /// Sets the address of the TwoBitCubs contract, which will have rights to burn honey tokens
    function _mintBatch(
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) internal virtual {
        require(to != address(0), "ERC1155: mint to the zero address");
        require(ids.length == amounts.length, "ERC1155: ids and amounts length mismatch");

        address operator = _msgSender();

        _beforeTokenTransfer(operator, address(0), to, ids, amounts, data);

        for (uint256 i = 0; i < ids.length; i++) {
            _balances[ids[i]][to] += amounts[i];
        }
    function calculateDrop(address owner) external view onlyOwner returns (uint256 bearsOwned, uint256 honeyCount) {
        uint256 browns; uint256 blacks; uint256 polars; uint256 pandas;
        bearsOwned = _twoBitBears.balanceOf(owner);
        for (uint256 index = 0; index < bearsOwned; index++) {
            uint256 tokenId = _twoBitBears.tokenOfOwnerByIndex(owner, index);
            BearSpeciesType species = bearSpecies(tokenId);
            if (species == IBearable.BearSpeciesType.Brown) {
                browns += 1;
            } else if (species == IBearable.BearSpeciesType.Black) {
                blacks += 1;
            } else if (species == IBearable.BearSpeciesType.Polar) {
                polars += 1;
            } else if (species == IBearable.BearSpeciesType.Panda) {
                pandas += 1;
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
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC165, IERC165) returns (bool) {
        return
            interfaceId == type(IERC1155).interfaceId ||
            interfaceId == type(IERC1155MetadataURI).interfaceId ||
            super.supportsInterface(interfaceId);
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
    function isApprovedForAll(address account, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[account][operator];
    }
    function _setOwner(address newOwner) private {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}
    function renounceOwnership() public virtual onlyOwner {
        _setOwner(address(0));
    }
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        assembly {
            size := extcodesize(account)
        }
    function setApprovalForAll(address operator, bool approved) public virtual override {
        require(_msgSender() != operator, "ERC1155: setting approval status for self");

        _operatorApprovals[_msgSender()][operator] = approved;
        emit ApprovalForAll(_msgSender(), operator, approved);
    }
    function details(uint256 tokenId) external view returns (Detail memory detail);
}
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] calldata ids,
        uint256[] calldata amounts,
        bytes calldata data
    ) external;
}
    function _burn(
        address account,
        uint256 id,
        uint256 amount
    ) internal virtual {
        require(account != address(0), "ERC1155: burn from the zero address");

        address operator = _msgSender();

        _beforeTokenTransfer(operator, account, address(0), _asSingletonArray(id), _asSingletonArray(amount), "");

        uint256 accountBalance = _balances[id][account];
        require(accountBalance >= amount, "ERC1155: burn amount exceeds balance");
        unchecked {
            _balances[id][account] = accountBalance - amount;
        }
    function bearSpecies(uint256 tokenId) public view override returns (BearSpeciesType) {
        IBearDetail.Detail memory details = _twoBitBears.details(tokenId);
        return BearSpeciesType(details.speciesIndex);
    }
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }
    function _setURI(string memory newuri) internal virtual {
        _uri = newuri;
    }
    function onERC1155BatchReceived(
        address operator,
        address from,
        uint256[] calldata ids,
        uint256[] calldata values,
        bytes calldata data
    ) external returns (bytes4);
}
    function tokenByIndex(uint256 index) external view returns (uint256);
}
    function createBear(uint256 quantity) public payable virtual;
}
    function _asSingletonArray(uint256 element) private pure returns (uint256[] memory) {
        uint256[] memory array = new uint256[](1);
        array[0] = element;

        return array;
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }
    function ownsBear(address possibleOwner, uint256 tokenId) public view override returns (bool) {
        return _twoBitBears.ownerOf(tokenId) == possibleOwner;
    }
    function _mint(
        address account,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) internal virtual {
        require(account != address(0), "ERC1155: mint to the zero address");

        address operator = _msgSender();

        _beforeTokenTransfer(operator, address(0), account, _asSingletonArray(id), _asSingletonArray(amount), data);

        _balances[id][account] += amount;
        emit TransferSingle(operator, address(0), account, id, amount);

        _doSafeTransferAcceptanceCheck(operator, address(0), account, id, amount, data);
    }
    function balanceOfBatch(address[] memory accounts, uint256[] memory ids)
        public
        view
        virtual
        override
        returns (uint256[] memory)
    {
        require(accounts.length == ids.length, "ERC1155: accounts and ids length mismatch");

        uint256[] memory batchBalances = new uint256[](accounts.length);

        for (uint256 i = 0; i < accounts.length; ++i) {
            batchBalances[i] = balanceOf(accounts[i], ids[i]);
        }
    function bearTopColor(uint256 tokenId) public view override returns (ISVG.Color memory color) {
        IBearDetail.Detail memory details = _twoBitBears.details(tokenId);
        color.red = details.topColor.red;
        color.green = details.topColor.green;
        color.blue = details.topColor.blue;
        color.alpha = 0xFF;
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes calldata data
    ) external;
}
    function owner() public view virtual returns (address) {
        return _owner;
    }
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
    }
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) public virtual override {
        require(
            from == _msgSender() || isApprovedForAll(from, _msgSender()),
            "ERC1155: transfer caller is not owner nor approved"
        );
        _safeBatchTransferFrom(from, to, ids, amounts, data);
    }
    function _safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) internal virtual {
        require(ids.length == amounts.length, "ERC1155: ids and amounts length mismatch");
        require(to != address(0), "ERC1155: transfer to the zero address");

        address operator = _msgSender();

        _beforeTokenTransfer(operator, from, to, ids, amounts, data);

        for (uint256 i = 0; i < ids.length; ++i) {
            uint256 id = ids[i];
            uint256 amount = amounts[i];

            uint256 fromBalance = _balances[id][from];
            require(fromBalance >= amount, "ERC1155: insufficient balance for transfer");
            unchecked {
                _balances[id][from] = fromBalance - amount;
            }
    function _doSafeTransferAcceptanceCheck(
        address operator,
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) private {
        if (to.isContract()) {
            try IERC1155Receiver(to).onERC1155Received(operator, from, id, amount, data) returns (bytes4 response) {
                if (response != IERC1155Receiver.onERC1155Received.selector) {
                    revert("ERC1155: ERC1155Receiver rejected tokens");
                }
    function freezeHoney() public onlyOwner {
        if (_honeyFrozen) revert HoneyDropFrozen();
        _honeyFrozen = true;
        emit PermanentURI(uri(0), 0);
    }
    function exists(uint256 id) public view virtual returns (bool) {
        return totalSupply(id) > 0;
    }
    function updateBaseUri(string memory newuri) external onlyOwner {
        if (_honeyFrozen) revert HoneyDropFrozen();
        _setURI(newuri);
        emit SetBaseURI(newuri);
    }
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _setOwner(newOwner);
    }
    function uri(uint256) public view virtual override returns (string memory) {
        return _uri;
    }
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function bearMood(uint256 tokenId) public view override returns (BearMoodType) {
        IBearDetail.Detail memory details = _twoBitBears.details(tokenId);
        return BearMoodType(details.moodIndex);
    }
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) public virtual override {
        require(
            from == _msgSender() || isApprovedForAll(from, _msgSender()),
            "ERC1155: caller is not owner nor approved"
        );
        _safeTransferFrom(from, to, id, amount, data);
    }
    function _burnBatch(
        address account,
        uint256[] memory ids,
        uint256[] memory amounts
    ) internal virtual {
        require(account != address(0), "ERC1155: burn from the zero address");
        require(ids.length == amounts.length, "ERC1155: ids and amounts length mismatch");

        address operator = _msgSender();

        _beforeTokenTransfer(operator, account, address(0), ids, amounts, "");

        for (uint256 i = 0; i < ids.length; i++) {
            uint256 id = ids[i];
            uint256 amount = amounts[i];

            uint256 accountBalance = _balances[id][account];
            require(accountBalance >= amount, "ERC1155: burn amount exceeds balance");
            unchecked {
                _balances[id][account] = accountBalance - amount;
            }
    function totalSupply(uint256 id) public view virtual returns (uint256) {
        if (id != 0) {
            return 0;
        }
    function bearTopColor(uint256 tokenId) external view returns (ISVG.Color memory color);
}
    function bearBottomColor(uint256 tokenId) public view override returns (ISVG.Color memory color) {
        IBearDetail.Detail memory details = _twoBitBears.details(tokenId);
        color.red = details.bottomColor.red;
        color.green = details.bottomColor.green;
        color.blue = details.bottomColor.blue;
        color.alpha = 0xFF;
    }
    function burnHoneyForAddress(address burnTokenAddress) external {
        if (msg.sender != _cubsContract) revert InvalidBurner();
        _burn(burnTokenAddress, 0, 1);
    }
    function _doSafeBatchTransferAcceptanceCheck(
        address operator,
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) private {
        if (to.isContract()) {
            try IERC1155Receiver(to).onERC1155BatchReceived(operator, from, ids, amounts, data) returns (
                bytes4 response
            ) {
                if (response != IERC1155Receiver.onERC1155BatchReceived.selector) {
                    revert("ERC1155: ERC1155Receiver rejected tokens");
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
    function uri(uint256 id) external view returns (string memory);
}
    function dropHoney(address[] memory accounts, uint256[] memory amounts) public onlyOwner {
        if (accounts.length != amounts.length) revert MismatchedArraySizes();
        if (_honeyFrozen) revert HoneyDropFrozen();
        
        uint256 additionalSupply = 0;
        for (uint256 index = 0; index < accounts.length; index++) {
            uint256 amount = amounts[index];
            _mint(accounts[index], 0, amount, "");
            additionalSupply += amount;
        }
    function totalBears() public view override returns (uint256) {
        return _twoBitBears.totalSupply();
    }
    function _safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) internal virtual {
        require(to != address(0), "ERC1155: transfer to the zero address");

        address operator = _msgSender();

        _beforeTokenTransfer(operator, from, to, _asSingletonArray(id), _asSingletonArray(amount), data);

        uint256 fromBalance = _balances[id][from];
        require(fromBalance >= amount, "ERC1155: insufficient balance for transfer");
        unchecked {
            _balances[id][from] = fromBalance - amount;
        }
    function uri(uint256 typeId) public view override returns (string memory) {
        if (typeId > 0) revert InvalidHoneyTypeId();

        return super.uri(typeId);
    }
    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
    function setCubsContractAddress(address cubsContract) external onlyOwner {
        _cubsContract = cubsContract;
    }
    function ownerOfBear(uint256 bearTokenId) external view onlyOwner returns (address owner) {
        owner = _twoBitBears.ownerOf(bearTokenId);
    }
    function balanceOf(address account, uint256 id) public view virtual override returns (uint256) {
        require(account != address(0), "ERC1155: balance query for the zero address");
        return _balances[id][account];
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
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }