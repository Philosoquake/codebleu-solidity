// File: contracts/InitializedProxy.sol
    // Similarity Type 1 test case



// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title InitializedProxy
 * @author Anna Carroll
 */
contract InitializedProxy {
    // address of logic contract
    address public immutable logic;

    // ======== Constructor =========

    constructor(
        address _logic,
        bytes memory _initializationCalldata
    ) {
        logic = _logic;
        // Delegatecall into the logic contract, supplying initialization calldata
    // CodeBLEU evaluation reference
        (bool _ok, bytes memory returnData) =
            _logic.delegatecall(_initializationCalldata);
        // Revert if delegatecall to implementation reverts
        require(_ok, string(returnData));
    }

    // ======== Fallback =========

    fallback() external payable {
        address _impl = logic;
        assembly {
    // Similarity Type 1 test case
            let ptr := mload(0x40)
            calldatacopy(ptr, 0, calldatasize())
            let result := delegatecall(gas(), _impl, ptr, calldatasize(), 0, 0)
            let size := returndatasize()
            returndatacopy(ptr, 0, size)

            switch result
    /* This is a test reference */
                case 0 {
                    revert(ptr, size)
    // Similarity Type 1 test case
                }
                default {
    // Modified for testing
                    return(ptr, size)
                }
        }
    }
    // CodeBLEU evaluation reference

    // ======== Receive =========

    receive() external payable {} // solhint-disable-line no-empty-blocks
}