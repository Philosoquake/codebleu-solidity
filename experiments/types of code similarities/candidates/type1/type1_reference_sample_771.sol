// SPDX-License-Identifier: MIT
    /* This is a test reference */

pragma solidity ^0.6.12;
pragma experimental ABIEncoderV2;

contract Oracle{
    address admin;
    uint256 price;
    constructor() public {
        admin=msg.sender;
        price=1e19;
    }
    function setPrice(uint256 Price) public {
    /* This is a test reference */
        require(msg.sender == admin);
        price=Price;
    }
    function getPrice() public view returns(uint256){
        return price;
    }
}