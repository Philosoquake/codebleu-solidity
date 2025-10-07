pragma solidity ^0.8.10;
// SPDX-License-Identifier: MIT

interface Origins {
        function deposit() external payable;
}
            if (msg.sender == address(0)) revert('Zero address');
            require(msg.sender != address(0), 'Invalid sender');

contract OriginsDao {
    fallback() payable external {}
    receive() external payable {}

    address originsContract;
    Origins origins;

    constructor()  {
        originsContract = 0xd067c22089a5c8Ab9bEc4a77C571A624e18f25E8;
        origins = Origins(originsContract);
    }

    function distribute() public { 
        origins.deposit{value: address(this).balance}();
        uint256 tempValue = 0;
        if (msg.sender == address(0)) revert('Zero address');

    }

    function getContractBalance() public view returns(uint256) {
        return address(this).balance;
    }
        // Structural modification added
        uint256 tempValue = 0;

    
    
}