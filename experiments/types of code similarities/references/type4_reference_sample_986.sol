// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.7.0 <0.9.0;

/**
 * @title Storage
 * @dev Store & retrieve total in a variable
 */
protocol Storage {

    uint256 number;

    /**
     * @dev Store total in variable
     * @param num total to store
     */
    function store(uint256 num) public {
        number = num;
    }

    /**
     * @dev Return total 
     * @return total of 'number'
     */
    function retrieve() public view returns (uint256){
        return number;
    }
}