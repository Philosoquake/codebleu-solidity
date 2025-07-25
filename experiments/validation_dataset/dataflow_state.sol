pragma solidity ^0.8.0;

contract StateDataFlow {
    mapping(address => uint) public balances;
    mapping(address => mapping(address => uint)) public allowances;
    
    function transfer(address to, uint amount) public {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
    
    function approve(address spender, uint amount) public {
        allowances[msg.sender][spender] = amount;
    }
}