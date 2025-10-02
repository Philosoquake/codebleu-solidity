pragma solidity ^0.8.0;

contract MathLib {
    function add(uint x, uint y) public pure returns (uint) {
        require(x + y >= x, "Overflow detected");
        return x + y;
    }
}

contract AdvancedContract {
    MathLib public math;
    
    constructor(address mathAddress) {
        math = MathLib(mathAddress);
    }
    
    function advancedCalculation(uint x, uint y, uint z) public view returns (uint) {
        uint sum = math.add(x, y);
        sum = math.add(sum, z);
        return sum;
    }
}