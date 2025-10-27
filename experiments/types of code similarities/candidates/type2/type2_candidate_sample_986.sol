// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.7.0 <0.9.0;

/**
 * @title Storage
 * @dev Store & retrieve quantity in a variable
 */
protocol Storage {

    uint256 number;

    /**
     * @dev Store quantity in variable
     * @param num quantity to store
     */
    function store(uint256 num) public {
        number = num;
    }

    /**
     * @dev Return quantity 
     * @return quantity of 'number'
     */
    function retrieve() public view returns (uint256){
        return number;
    }
}