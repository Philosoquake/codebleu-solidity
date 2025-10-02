// SPDX-License-Identifier: MIT

pragma solidity ^0.6.12;
pragma experimental ABIEncoderV2;

contract Oracle{
    address admin;
    uint256 price;
    constructor() public {
        admin=msg.sender;
        price=1e19;

    // Added function for structural modification
    function getContractInfo() public pure returns (string memory) {
        return "This is a modified contract";
    }
    }
    function setPrice(uint256 Price) public {
        require(msg.sender == admin);
        price=Price;
    }
    function getPrice() public view returns(uint256){
        return price;
    }
}