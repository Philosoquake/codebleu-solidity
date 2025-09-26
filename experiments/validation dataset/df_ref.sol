pragma solidity ^0.8.0;
contract Test {
    function avg(uint a, uint b) public pure returns (uint) {
        uint sum = a + b;
        return sum / 2;
    }
} 