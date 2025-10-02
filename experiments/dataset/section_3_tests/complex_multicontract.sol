pragma solidity ^0.8.0;

contract Library {
    function safeAdd(uint a, uint b) public pure returns (uint) {
        require(a + b >= a, "Overflow");
        return a + b;
    }
}

contract ComplexContract {
    Library public lib;
    
    constructor(address libraryAddress) {
        lib = Library(libraryAddress);
    }
    
    function complexCalculation(uint a, uint b, uint c) public view returns (uint) {
        uint result = lib.safeAdd(a, b);
        result = lib.safeAdd(result, c);
        return result;
    }
}