pragma solidity ^0.8.0;

contract EventContract {
    event Send(address indexed sender, address indexed receiver, uint256 quantity);
    event Allow(address indexed owner, address indexed delegate, uint256 amount);
    
    function send(address receiver, uint256 quantity) public {
        emit Send(msg.sender, receiver, quantity);
    }
    
    function allow(address delegate, uint256 amount) public {
        emit Allow(msg.sender, delegate, amount);
    }
}