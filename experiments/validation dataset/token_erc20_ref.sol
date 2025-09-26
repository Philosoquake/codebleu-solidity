pragma solidity ^0.8.0;

contract MyToken {
    string public tokenName = "My Token";
    string public tokenSymbol = "MTK";
    uint8 public tokenDecimals = 18;
    uint256 public tokenSupply;
    
    mapping(address => uint256) public balances;
    mapping(address => mapping(address => uint256)) public approvals;
    
    event Transfer(address indexed sender, address indexed receiver, uint256 amount);
    event Approval(address indexed owner, address indexed delegate, uint256 value);
    
    constructor(uint256 supply) {
        tokenSupply = supply;
        balances[msg.sender] = supply;
    }
    
    function transfer(address receiver, uint256 amount) public returns (bool) {
        require(balances[msg.sender] >= amount, "Not enough balance");
        balances[msg.sender] -= amount;
        balances[receiver] += amount;
        emit Transfer(msg.sender, receiver, amount);
        return true;
    }
    
    function approve(address delegate, uint256 value) public returns (bool) {
        approvals[msg.sender][delegate] = value;
        emit Approval(msg.sender, delegate, value);
        return true;
    }
}