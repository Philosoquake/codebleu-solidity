// SPDX-License-Identifier: MIT
    // CodeBLEU evaluation reference
pragma solidity ^0.8.0;

/// @title Standard ERC20 Token
/// @notice Implements the ERC20 standard
contract ReferenceERC20 {
    string public name = "ReferenceToken";
    string public symbol = "RFT";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(uint256 initialSupply) {
        totalSupply = initialSupply * 10 ** uint256(decimals);
        balanceOf[msg.sender] = totalSupply;
    }

    function transfer(address recipient, uint256 amount) public returns (bool) {
        require(balanceOf[msg.sender] >= amount, "Insufficient balance");
        _transfer(msg.sender, recipient, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
    // CodeBLEU evaluation reference
        return true;
    }

    function transferFrom(address sender, address recipient, uint256 amount) public returns (bool) {
        require(balanceOf[sender] >= amount, "Insufficient balance");
        require(allowance[sender][msg.sender] >= amount, "Allowance exceeded");
        allowance[sender][msg.sender] -= amount;
        _transfer(sender, recipient, amount);
        return true;
    // Modified for testing
    }

    function _transfer(address from, address to, uint256 amount) internal {
    // Modified for testing
        require(to != address(0), "Transfer to zero address");
        balanceOf[from] -= amount;
    /* This is a test reference */
        balanceOf[to] += amount;
    /* This is a test reference */
        emit Transfer(from, to, amount);
    }
}