// File: contracts/TSE.sol




// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/// @title: The Sparkler Editions
/// @author: manifold.xyz

import "./ERC1155Creator.sol";

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//                                                                                                                                                                             //
//                                                                                                                                                                             //
//                                                                                                                                                                             //
//                                                                                                                                                                             //
//                         ``                                                                                                                                                  //
//                `.      /.                                                                                                                                                   //
//                 `//` -s.                             `.`    ``                                                                                                              //
//                   -ysm/:----.``                        .//-:.                                                                                                               //
//             ``.-:/+odh-```                           `-::so.                                                                                                                //
//              ``     .m.-.                               `-``                                                                                                                //
//                      /o ./-                             :`                                                                                                                  //
//                       s`  -+-                  .  `     +                                                                                                                   //
//                       `/   `/o-        `       .o+`     s                                                                                                                   //
//                        .     .oo-       .      `.+`    .s                                                                                                                   //
//                                -ss.      -       /     +/              `                                                                                                    //
//                                  :hs.    `:      /:    h-          `: `:               `.``:                                                                                //
//                                   `+ds.   `/   ` `h   `N`  `:.   ```+so-`               .sh:                                                                                //
//                                 :. `:sms.  .+  :  h-  :m   :+` `..-:+my:-`          `-.`.- -.                                                                               //
//             `         ``..       syo` .yNo. -+ :-`oh  sy  -y      -o-o`         `-/:-                                                                                       //
//             /            `-::-``---s/:. :dNo`:+`h./M. mo -N-    :ho  `       ./+/.                                                                                          //
//             s                ./+o/` ` -+o-/mNoooy+yNy-M:-Nh   /dd-       `:ss/`                                                                                             //
//             o: `---.             -oys+. `+hydMNNhNsNMyM/NM- +mMo   `  -ohs/`               .                                                                                //
//       `.-:/+hms+.                   `:sdh+:/yMMMMMdMMMMNMdoNMd..//+ohds:                  `/                                                                                //
//            .hoso+-:::////:-.`      `-:///shmdymMMMMMMMMMMMMMmymmdmmy/:::://::-.`          o-                                                                                //
//           -+`  `-/:-` ``.:/osyyyyso+/::/+shmMMMMMMMMMMMMMMMMMMMMMNdhys+/:.```   `..--::///m//::-.                                                                           //
//          -.        `.`       ```.:/oyhdmNNmmmMMMMMMMMMMMMMMMMMMNddddhhhhhhyyyssoo+++///::yhh.`                                                                              //
//                                       ``.:+ydMMMMMMMMMMMMMMMNmhsoo+//:--..``````       .+- :o`                                                                              //
//                                 -:-.-/oyhmmNNMMMMMMMMMMMMMMMNNmmhyo/:-.`              .-`   `/`                                                                             //
//                              `.-+yyyhddddhhhmMmmmMMMMMMMMMMMNdyso+oossssso+/:-.``    ``       .                                                                             //
//                         `.-:::::---...`.:/ososdNMmMMMMMMMMmshNmssso/:-.```........`                                                                                         //
//                                     .:++/:/ydMMd/dMNMMMMMM+y/./y+.`.-----.`                                                                                                 //
//                                 .-//:-.-oyo+hh/`sMomMdMMMMo.oso:.-.                                                                                                         //
//                             ``-:-.` `//:..-s/` +Mo NM:mMoNd--.-.`  .-:/::::::.     ``.   :s `s:                                                                             //
//                     `` ```....     `.`+`-o:`  :No `MN`yM-/M.     -o+-`      `/-    `.:o:-m: sd::.                                                                           //
//                      +o/.`        ```.+dd-`  -No  .My /M` so   `ss`          `+        /Ny`/N.  .`                                                                          //
//                     `--:         `...--h/-.``ms   -M: .N  `y   ys           `o`        yh.+N+...`            .`          `--                                                //
//                                        /    hs    /N   y   .. `M/        `.//`        /N. hs-: `::.         /Nh         :dm/.                                               //
//                                            ss     +s  -y:     `Nd` -sssso+/`         `m+ +N/yy`dh-`        -NM-        oMd`-`                                               //
//                                           +s      s-  ..-      +Mm/`..`              +d /Mo+M:+m `.       `mM+        yMh` :                                                //
//                                          :s       o             /NMNy-               y:/-/`Ms: :-.        hMh        yMh` /                                                 //
//                                         .o        :              `+dMMd-             `-    s-            oMm`       yMd``/`                                                 //
//                                        `+         `             ``  /mMMo        ``                     -MM-  .`   oMm.--                                                   //
//                                    `  `/       ``         `:oo+/--:/:.dMMo     -:-m/        ``  `      `mM+`/oom` :Mm:.     `   `       `.     `.                           //
//                                     -+y`    -::--:::-`  .odo.`      o`-MMN  /mh- /Mh  .sm+//Ns /Ns     yMy:o--dN`.NM-    /ys:/ yN:       .+`  -/                            //
//                                    `-+/-.  ::`      `::oms.        .o  MMM .NMo .mMo /NM/ +MN.-Nm::`  /MNo-`+Nm: hMo   .dMo::`sMs-:   -:-.:s/+s`                            //
//                                      :     +/-       `hNo:.`    `-:/` -MMy`dMh``hMd`/NM+ /NM: /y+:Ns `mMs.:hd+` /Md   .mMy:`  sy:yN+ :.   `+hNo/:-..`                       //
//                                      `      -:       yN: `.-:::::.`  `dMh`yMd``yMm/-mMy -NMs -.  hMh sMhs//-`  .NM-  ./Mm`  `-` +MM/--  ./o-`y````````                      //
//                                                     .Mo             -dNs`+MN//hMy.` NM../Md`:-  +MM+.NNym     `yMy `-``ds `--  .NMh-: `::.   /.                             //
//                                                     -M-           .omy- :NN:ydh:    /y...N//-  .NMm`+-/+N    `+/M+--`  `::-`   +Md:/ ```     `-                             //
//                                                      ho        .:oy+.  .mM+ ``           ::.   yMM/:-  `N-  `+. :-`            -d+:           `                             //
//                                                      `//:---:///:.    `hMs                    `NMh.+    /o `/.                   `                                          //
//                                                          ````         sMd`  `-..              .MN-o`     ---`                                                               //
//                                                                      /MN.   ./y:               yy+`                                                                         //
//                                                                     -NM/    `- ``               `                                                                           //
//                                                                     dMy     `                                                                                               //
//                                                                     oN-                                                                                                     //
//                                                                                                                                                                             //
//                                                                                                                                                                             //
//                                                                                                                                                                             //
//                                                                                                                                                                             //
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


contract TSE is ERC1155Creator {
    constructor() ERC1155Creator() {}
}

// File: contracts/ERC1155Creator.sol




// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/// @author: manifold.xyz

import "@openzeppelin/contracts/proxy/Proxy.sol";
import "@openzeppelin/contracts/utils/Address.sol";
import "@openzeppelin/contracts/utils/StorageSlot.sol";

contract ERC1155Creator is Proxy {

    constructor() {
        assert(_IMPLEMENTATION_SLOT == bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1));
        StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value = 0x142FD5b9d67721EfDA3A5E2E9be47A96c9B724A4;
        Address.functionDelegateCall(
            0x142FD5b9d67721EfDA3A5E2E9be47A96c9B724A4,
            abi.encodeWithSignature("initialize()")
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
    function functionCallWithValue(
        address target,
        bytes memory data,
        uint256 value
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }
    function _fallback() internal virtual {
        _beforeFallback();
        _delegate(_implementation());
    }
    function isContract(address account) internal view returns (bool) {
        // This method relies on extcodesize, which returns 0 for contracts in
        // construction, since the code is only stored at the end of the
        // constructor execution.

        uint256 size;
        assembly {
            size := extcodesize(account)
        }
    function _implementation() internal override view returns (address) {
        return StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value;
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
     * function in the contract matches the call data.
     */
    fallback() external payable virtual {
        _fallback();
    }
    function getUint256Slot(bytes32 slot) internal pure returns (Uint256Slot storage r) {
        assembly {
            r.slot := slot
        }
    function functionCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0, errorMessage);
    }
    function getBytes32Slot(bytes32 slot) internal pure returns (Bytes32Slot storage r) {
        assembly {
            r.slot := slot
        }
    function getBooleanSlot(bytes32 slot) internal pure returns (BooleanSlot storage r) {
        assembly {
            r.slot := slot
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
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionDelegateCall(target, data, "Address: low-level delegate call failed");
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
     function implementation() public view returns (address) {
        return _implementation();
    }
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCall(target, data, "Address: low-level call failed");
    }
     * @dev Fallback function that delegates calls to the address returned by `_implementation()`. Will run if call data
     * is empty.
     */
    receive() external payable virtual {
        _fallback();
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
    function functionStaticCall(
        address target,
        bytes memory data,
        string memory errorMessage
    ) internal view returns (bytes memory) {
        require(isContract(target), "Address: static call to non-contract");

        (bool success, bytes memory returndata) = target.staticcall(data);
        return verifyCallResult(success, returndata, errorMessage);
    }
    function _beforeFallback() internal virtual {}
}
    function getAddressSlot(bytes32 slot) internal pure returns (AddressSlot storage r) {
        assembly {
            r.slot := slot
        }
    }
}