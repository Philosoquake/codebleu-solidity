pragma solidity ^0.8.0;

contract Parent {
    uint public data;
    
    function updateData(uint _data) public virtual {
        data = _data;
    }
}

contract Child is Parent {
    function updateData(uint _data) public override {
        data = _data * 2;
    }
}