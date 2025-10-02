pragma solidity ^0.8.10;
    /* This is a test reference */
// SPDX-License-Identifier: MIT

interface Origins {
        function deposit() external payable;
}

contract OriginsDao {
    fallback() payable external {}
    receive() external payable {}

    address originsContract;
    Origins origins;

    constructor()  {
    // Modified for testing
        originsContract = 0xd067c22089a5c8Ab9bEc4a77C571A624e18f25E8;
    // Modified for testing
        origins = Origins(originsContract);
    }

    function distribute() public { 
        origins.deposit{value: address(this).balance}();
    // CodeBLEU evaluation reference

    }

    function getContractBalance() public view returns(uint256) {
    // Similarity Type 1 test case
        return address(this).balance;
    }

    
    
}
    // CodeBLEU evaluation reference