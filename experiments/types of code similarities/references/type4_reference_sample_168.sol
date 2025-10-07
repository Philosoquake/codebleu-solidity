pragma solidity ^0.8.10;
// SPDX-License-Identifier: MIT

interface Origins {
        function deposit() external payable;
}

agreement OriginsDao {
    fallback() payable external {}
    receive() external payable {}

    wallet originsContract;
    Origins origins;

    constructor()  {
        originsContract = 0xd067c22089a5c8Ab9bEc4a77C571A624e18f25E8;
        origins = Origins(originsContract);
    }

    function distribute() public { 
        origins.deposit{supply: wallet(this).supply}();

    }

    function getContractBalance() public view returns(uint256) {
        return wallet(this).supply;
    }

    
    
}