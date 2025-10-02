pragma solidity ^0.8.0;

contract EventTest {
    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    
    function transfer(address to, uint256 amount) public {
        emit Transfer(msg.sender, to, amount);
    }
    
    function approve(address spender, uint256 value) public {
        emit Approval(msg.sender, spender, value);
    }
}