pragma solidity ^0.8.0;

contract ComplexFlow {
    uint public output;
    
    function compute(uint x, uint y, uint z) public {
        uint sum = x + y;
        uint product = sum * z;
        uint half = product / 2;
        output = half + 10;
    }
}