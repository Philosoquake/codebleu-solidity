pragma solidity ^0.8.0;

contract StateFlow {
    mapping(address => uint) public accounts;
    mapping(address => mapping(address => uint)) public permissions;
    
    function send(address recipient, uint value) public {
        require(accounts[msg.sender] >= value, "Not enough funds");
        accounts[msg.sender] -= value;
        accounts[recipient] += value;
    }
    
    function authorize(address delegate, uint value) public {
        permissions[msg.sender][delegate] = value;
    }
}