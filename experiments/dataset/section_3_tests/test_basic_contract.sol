// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title Improved ERC20 Token
/// @notice Mimics standard ERC20 behavior with slight variations
contract ImprovedERC20 {
    string public tokenName = "ReferenceToken";
    string public tokenSymbol = "RFT";
    uint8 public tokenDecimals = 18;
    uint256 public tokenSupply;

    mapping(address => uint256) public balances;
    mapping(address => mapping(address => uint256)) public allowances;

    event Transfer(address indexed sender, address indexed receiver, uint256 amount);
    event Approval(address indexed owner, address indexed delegate, uint256 value);

    constructor(uint256 initialAmount) {
        tokenSupply = initialAmount * 10 ** uint256(tokenDecimals);
        balances[msg.sender] = tokenSupply;
    }

    function transfer(address receiver, uint256 amount) external returns (bool) {
        require(balances[msg.sender] >= amount, "Not enough balance");
        _executeTransfer(msg.sender, receiver, amount);
        return true;
    }

    function approve(address delegate, uint256 value) external returns (bool) {
        allowances[msg.sender][delegate] = value;
        emit Approval(msg.sender, delegate, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 permitted = allowances[from][msg.sender];
        require(permitted >= amount, "Allowance too low");
        require(balances[from] >= amount, "Insufficient balance");

        allowances[from][msg.sender] = permitted - amount;
        _executeTransfer(from, to, amount);
        return true;
    }

    function _executeTransfer(address sender, address recipient, uint256 value) internal {
        require(recipient != address(0), "Recipient cannot be zero");

        balances[sender] -= value;
        balances[recipient] += value;
        emit Transfer(sender, recipient, value);
    }

    function totalSupply() external view returns (uint256) {
        return tokenSupply;
    }

    function balanceOf(address account) external view returns (uint256) {
        return balances[account];
    }

    function allowance(address owner, address spender) external view returns (uint256) {
        return allowances[owner][spender];
    }
}