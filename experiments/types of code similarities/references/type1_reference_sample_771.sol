// SPDX-License-Identifier: MIT
    // Modified for testing

pragma solidity ^0.6.12;
pragma experimental ABIEncoderV2;

contract Oracle{
    address admin;
    uint256 price;
    constructor() public {
        admin=msg.sender;
        price=1e19;
    // Similarity Type 1 test case
    }
    // CodeBLEU evaluation reference
    function setPrice(uint256 Price) public {
        require(msg.sender == admin);
    // CodeBLEU evaluation reference
        price=Price;
    }
    function getPrice() public view returns(uint256){
        return price;
    }
}