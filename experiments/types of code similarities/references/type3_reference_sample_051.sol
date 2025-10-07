// File: contracts/GUNNAR.sol




// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/// @title: Gunnar Magnus
/// @author: manifold.xyz

import "./ERC721Creator.sol";

////////////////////////////////////////////////////////////////////////////////////////////////
//                                                                                            //
//                                                                                            //
//        ╠╠╬╢╣╬╢╢╠╬╬╟╣╬╢╬╬╬╬╬╬╬╣▓▓▓╬╬╟╣╬╢╬╬╬╬╬╬╬▓╣▒░▒▒╠╟╣╬╩░░░░░░░░░╟╬╬╟╬╬╢╠╠▒▒░░╠╠╠╠╠╠╠╠    //
//        ╢╬╢╣╢╢╣╣╢╢╢╢╣╬╠╬╠╠╠╢╢╣╢╬╠╠╠╠╠╬╠╬╫▓████▒╬╩╠╠╠╠╬╬╬╣▒░░░░░░░░░░╠╠╠╠╠╠╠╠╬╠╠╠╠╢╣╣╠╬╠╩    //
//        ╠╠╬╢╢╣╢╠╬╠╠╬╢╬╢╬╠╠╠╬╠╬╬╢╢╢╣╢╬╠╠╠╠╠╬╠╬╫▓╢░╠░░░░░╠╬╠░░░░░░░░░░░╠╠╠╠╠╠╠╠╠╠╠╠╬╠╬╠╩░░    //
//        ╠╬╢╢╬╬╟╢╢╢╢╢╢╣╢╬╠╠╠╠╠╬╫▓╢╢╣╢╬╠╠╠╠╠╬╠╬╫▓▒╠▒╠░░░░╠╠╠░░░░░░░░░░╠╠╠╢╣╬╬╬╬╬╠╠╠╠╩░░░▒░    //
//        ╠╢╣╬╢╬╢╢╢╢╣╠╢╣╬╠╬╬╬╢╬╟╣▓▓▓╬╢╬█╬╢╬╬██▓╬╬▒▄▒╠▒░░░╠╠╩░░╠▒░░░░╠╠░╠╠╢╢╢╬╬╬╬╠╠░░░░░░╚╚    //
//        ╢╢╢╠╟╬╢╢╢╢╢╠╢╢╣╣╣╬╬╢╠╠╢▓╢╢╣╢╬██████████████▒╠╠╠╫╬▒░╠╢▒▒░░░░░░╠╠╬╬╬╬╠╠╠▒░░░░░░░░░    //
//        ╠╢╠╢╢╢╢╢╢╢╢╢╢╢▓██▒╬╬╢╢╬╬█████████████████████╣╣╬╢▒▒╢╢╢▒╠╠▒░░░╠╠╬╬╠╬╬╠╬╠░╠░╠▒▒░░░    //
//        ╠╢╠╢╢╢╟╢╢╢╢╢╬╢╬╢╣╢╬╬╬▓████████████████████████▒╢╣▓╬╢╬╠╠╟╣▓▓▒╠╠╠╠╠╢╠╬╟╬╬▒░░░╩░░░░    //
//        ╬╢╢╢╢╢╢╣╣╣╣╣╢╬╠╠╠╬╬╬███████████████████████████▓╢╬╬╠╩╠╟╢╬╬╬╠╢╠╬╠╠╠╢╣╢╬╢╣╬▒░░░░░░    //
//        ╢╣╬╢╢╣╢╣▓╣╣╢╢╢╠╬╬╬╬██████████████████████████████▒╬╠╠╠╠╠╠░░╟╢╠╟╠╩╠╠╠╬╬╬╬╣╬▒░░░░╦    //
//        ╬╬╢╢╢╬╢╢╢╣╣╣╣╢╢╬╢╢╣███████████████████████████████▒╠╠╠╠╬╫▒░░╠╠╠╠░░╚╠╠╠╠▒▒╠▄▄▓▓▓▓    //
//        ╢╬╬╢╣╬╢╣╢╢╣▓╣╢╢╬╢╬╫████████████████████████████████▌╠▒░░░░╠╠╟╣▓▒╠╠╠▒╣╣▓▓▓▓▓╬╬╠╠╠    //
//        ╣╠╬╢╣╬╠╬╬╬╢╣▒╬╠╬╬╬╫██████████████████████████████████▄▄▄▄▄▄▓▓▓▓▓▓▓▓▓▓▓▓╣╣▓▒▒╣▓╣╬    //
//        ╣▒╬╬╢╣╬╢╠╬╢╢▓▓╣╬╬╢╣██████████████████████████████████████████████████▌╠╠╣▓▓▓╬╬╠╢    //
//        ╬╬╬╠╢╣╣╬╢╢╣▓▓▓▓▓╬▓████████████████████████████████████████████████████▓▓▓▓▒╬╩░╠╟    //
//        ╢╣╣╣▓▓▓▓▓▓▓██████████████████████████████████████████████████████████▓▒╬╠╠╠╠╠╠╟╣    //
//        ╬╢╬╬╬╬╬╢▓████████████████████████████████████╩███▓▓▓▓███████████████▒╢╣╬╠░╠╬╬╠╠╣    //
//        ╢╬╬╠╠╬▓██████████████████████████████████████▒░╙Γ`   ╟██████████▓▓▓╢╢╬╬╬░░░░╠╠╬╬    //
//        ╣╣╬╠╠█████████████████████████████╬╬╬╬░╟██████▒░     ^████╬╬▓▓▓▓▓▒╬╣▒╬╠╢╬▒╠╠╩░╠╫    //
//        ╢╠╬╠██████████████████████████████▓▒╬▒░╟██████▓╦»    '╠╬╢╣▓╣╢╠╢▓▓▓▓▓▓▒▒╠╠╬╬╠╠╢╠╟    //
//        ╠╬╬▒║██████████████████████████████▓▒╬╫▓██████▓▒▒`\   ╠╠╫▓▓╣╬╠╢▓▓▓▓▓▓▓╬╠╠░░░╠╬╬╢    //
//        ╬╬╠╠╠╬▀█████████████████████████████▓▓▓▓█████▒╫█▓▒╦,.¡╟╬╢▓▓╣╢╢╣▓▓▓▓▓▓▓▒▒╩╠╠╠╠╠╠╟    //
//        ╣╣╣╢╢╬╬╬╠╬╬╬██████████▓██████████████▓▓▓██████▓╬▓▓▓▓▒╗╟▒╢▓▓▓╬╢╬╣▓▓▓▓▓▓▒╬▒░╠╠╠╠╟╣    //
//        ╢╢╢╬╬╠╢╢╬╬╢╬╬╠╟▓╬▓╢╬╬╬╣╣╬███████████████▓╟██▓▒╦░, ╙▓╣╬▓▓▓▓╢▓▓╣╣▓█▓▓╣▓▓▓▒╬╟╠╠▒╠╬╢    //
//        ╬╢╢╬╬╠╬╢╬╟▓╣▒╣╬╢╬▓╣▓▓╬╬╬╠███████████████▓▓▓▓▓▓╢╬▒░▐╣▓▓▓▓▓▒╩╬╣▒╬▓▓▓▒╢╢▓╣▓▒╣╣▒╫▓▓▓    //
//        ╬╬╬╠╠╠╠╬╢╣╬╢▓╬╢╬▓▓▒╬╬╠╠╠╠╫████████████████▓▓╣▓▓▒░░╫▓█▓▓▓▒╬░╠╠╠╟▓▓╣╬╠╢▓▒╣╬╠╠╬╬╣▓▓    //
//        ╠╠╬╠╠╟╠╠╠╠╠╬╠╫╬▓╬╬╬╠╠╠╠╣▓███████████████████▓▓╣▓╣╢▓▓▓▓▓▒╬░░╠╠╟╫▓▓▒╢╢╢▓▓╣╣╣╬╠░╠╟╣    //
//        ╢╢╢╢╠╬╠╠╠╠╠╠╢▓█▒╬╬╠╠╟▓▓╬▓█████████████████████▓▓▓▓█▓╣╣▓▒▒░░╠╠╬╢█▓▒╬╢╢▓▓╣╣▓╬╩╠╠╢╢    //
//        ╢╢╢╬╬╠╠╠╠╟╢╣╣╬▓▒╣╣╣▓╬▓███████████████████████████╬██╬╢╣╬░░░╠╠╠╠╟▓▓╣╣╣▓▓╣▓▓▒▒╠╬╬╟    //
//        ╢╢╢╢╠╠╠╠╠╠╢▓▓▓▓╬▓▒╣▓█████████████████████████╬╩╚╓███╢╢╣▒╣▒▒╠╚╚░╚╠╣▓▓▓▓╣▓▓▒╬╠╠╠╠╠    //
//        ╣╢╢╬╢╬╠╬╬╠╟╣▓▓▓╣╣▓████████████████████████▓╠░░░▓█████▓╬╬╬╬╢╢▒░░░░╚╠╢▓▓▓▓▒╬╠╬╠╠╠╠    //
//        ╣╣╣╣╬╬╠╠╠╠╬╢╣╣▓▓██████████████████████▓▓▓╬╬╬░▄█████████╬╢╣╠╟╣╣╣╠╠▒░╠╢╢╣╬╬╠╠╠╩╩╩░    //
//        ╣╣╣╣╣╬╬╠╠╬╬╬╢╠╬███████████████████████████████████████████▓▓▓▓▓▓▓╣▒╣╢╢╣╣╢╠╠▒░░░░    //
//        ╣╣╣╣╣╬╬╬╟╬╬▄▓███████████████████████████████████████████████████▓▓▓▓▓▓▓▓▓▓▓╣╣╢╠╠    //
//        ╣╣╣╣╣╬╬╬▓█████████████████████████████████████████████████████████████▓▓╢▓▓▓▓▓╣╣    //
//        ╣▓╣▓▓██████████████████████████████████████████████████████████████████████▓▓▓▓▓    //
//        ████████████████████████████████████████████████████████████████████████████████    //
//        ████████████████████████████████████████████████████████████████████████████████    //
//        ████████████████████████████████████████████████████████████████████████████████    //
//        ████████████████████████████████████████████████████████████████████████████████    //
//                                                                                            //
//                                                                                            //
//                                                                                            //
//                                                                                            //
////////////////////////////////////////////////////////////////////////////////////////////////


contract GUNNAR is ERC721Creator {
    constructor() ERC721Creator("Gunnar Magnus", "GUNNAR") {}
}

// File: contracts/ERC721Creator.sol




// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/// @author: manifold.xyz

import "@openzeppelin/contracts/proxy/Proxy.sol";
import "@openzeppelin/contracts/utils/Address.sol";
import "@openzeppelin/contracts/utils/StorageSlot.sol";

contract ERC721Creator is Proxy {
    
    constructor(string memory name, string memory symbol) {
        assert(_IMPLEMENTATION_SLOT == bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1));
        StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value = 0xe4E4003afE3765Aca8149a82fc064C0b125B9e5a;
        Address.functionDelegateCall(
            0xe4E4003afE3765Aca8149a82fc064C0b125B9e5a,
            abi.encodeWithSignature("initialize(string,string)", name, symbol)
        );
    }
        
    /**
     * @dev Storage slot with the address of the current implementation.
     * This is the keccak-256 hash of "eip1967.proxy.implementation" subtracted by 1, and is
     * validated in the constructor.
     */
    bytes32 internal constant _IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    /**
     * @dev Returns the current implementation address.
     */
     * @dev Fallback function that delegates calls to the address returned by `_implementation()`. Will run if call data
     * is empty.
     */
    receive() external payable virtual {
        _fallback();
    }
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        assembly {
            size := extcodesize(account)
        }
    function getBytes32Slot(bytes32 slot) internal pure returns (Bytes32Slot storage r) {
        assembly {
            r.slot := slot
        }
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
    }
    function getUint256Slot(bytes32 slot) internal pure returns (Uint256Slot storage r) {
        assembly {
            r.slot := slot
        }
    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }
    function _beforeFallback() internal virtual {}
}
    function getBooleanSlot(bytes32 slot) internal pure returns (BooleanSlot storage r) {
        assembly {
            r.slot := slot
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
     * function in the contract matches the call data.
     */
    fallback() external payable virtual {
        _fallback();
    }
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        return functionStaticCall(target, data, "Address: low-level static call failed");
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
    function _fallback() internal virtual {
        _beforeFallback();
        _delegate(_implementation());
    }
 *     function _setImplementation(address newImplementation) internal {
 *         require(Address.isContract(newImplementation), "ERC1967: new implementation is not a contract");
 *         StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value = newImplementation;
 *     }
 * }
 * ```
 *
 * _Available since v4.1 for `address`, `bool`, `bytes32`, and `uint256`._
 */
library StorageSlot {
    struct AddressSlot {
        address value;
    }
    function getAddressSlot(bytes32 slot) internal pure returns (AddressSlot storage r) {
        assembly {
            r.slot := slot
        }
     function implementation() public view returns (address) {
        return _implementation();
    }
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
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
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function _delegate(address implementation) internal virtual {
        assembly {
            // Copy msg.data. We take full control of memory in this inline assembly
            // block because it will not return to Solidity code. We overwrite the
            // Solidity scratch pad at memory position 0.
            calldatacopy(0, 0, calldatasize())

            // Call the implementation.
            // out and outsize are 0 because we don't know the size yet.
            let result := delegatecall(gas(), implementation, 0, calldatasize(), 0, 0)

            // Copy the returned data.
            returndatacopy(0, 0, returndatasize())

            switch result
            // delegatecall returns 0 on error.
            case 0 {
                revert(0, returndatasize())
            }
    function _implementation() internal override view returns (address) {
        return StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value;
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
    }
}