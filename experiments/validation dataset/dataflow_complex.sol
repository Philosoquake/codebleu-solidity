pragma solidity ^0.8.0;

contract ComplexDataFlow {
    uint public result;
    
    function calculate(uint a, uint b, uint c) public {
        uint temp1 = a + b;
        uint temp2 = temp1 * c;
        uint temp3 = temp2 / 2;
        result = temp3 + 10;
    }
}