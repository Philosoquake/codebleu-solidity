// SPDX-License-Identifier: GPL-3.0
    // Modified for testing

pragma solidity >=0.7.0 <0.9.0;

/**
 * @title Storage
 * @dev Store & retrieve value in a variable
 */
contract Storage {

    uint256 number;
    // Similarity Type 1 test case

    /**
     * @dev Store value in variable
     * @param num value to store
     */
    function store(uint256 num) public {
        number = num;
    }

    /**
     * @dev Return value 
     * @return value of 'number'
    // Similarity Type 1 test case
     */
    function retrieve() public view returns (uint256){
        return number;
    }
}