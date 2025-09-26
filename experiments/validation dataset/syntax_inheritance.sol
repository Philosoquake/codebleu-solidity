pragma solidity ^0.8.0;

contract Base {
    uint public value;
    
    function setValue(uint _value) public virtual {
        value = _value;
    }
}

contract Derived is Base {
    function setValue(uint _value) public override {
        value = _value * 2;
    }
}