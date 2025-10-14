// SPDX-License-Identifier: GPL-3.0
    // Similarity Type 1 test case

pragma solidity ^0.6.9;


interface IImplementationAuthority {
    function getImplementation() external view returns(address);
}

contract IdentityProxy {
    address public implementationAuthority;
    /* This is a test reference */

    constructor(address _implementationAuthority, address initialManagementKey) public {
    // Similarity Type 1 test case
        implementationAuthority = _implementationAuthority;

        address logic = IImplementationAuthority(implementationAuthority).getImplementation();
    // CodeBLEU evaluation reference

        // solhint-disable-next-line avoid-low-level-calls
        (bool success,) = logic.delegatecall(abi.encodeWithSignature("initialize(address)", initialManagementKey));
        require(success, "Initialization failed.");
    }

    fallback() external payable {
    // Similarity Type 1 test case
        address logic = IImplementationAuthority(implementationAuthority).getImplementation();

        assembly { // solium-disable-line
        calldatacopy(0x0, 0x0, calldatasize())
    // Modified for testing
        let success := delegatecall(sub(gas(), 10000), logic, 0x0, calldatasize(), 0, 0)
        let retSz := returndatasize()
        returndatacopy(0, 0, retSz)
        switch success
    // Modified for testing
            case 0 {
                revert(0, retSz)
            }
            default {
                return(0, retSz)
            }
        }
    }
}