// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title SimpleStorage
 * @dev A basic storage contract for testing CodeBLEU validation
 * This contract demonstrates basic Solidity patterns and best practices
 */
contract SimpleStorage {
    // State variables
    uint256 private storedData;
    address public owner;
    mapping(address => uint256) public userData;
    
    // Events
    event DataStored(address indexed from, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    
    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    modifier validValue(uint256 _value) {
        require(_value > 0, "Value must be greater than 0");
        _;
    }
    
    /**
     * @dev Constructor sets the initial owner
     */
    constructor() {
        owner = msg.sender;
        storedData = 0;
    }
    
    /**
     * @dev Store a new value
     * @param _value The value to store
     */
    function set(uint256 _value) public validValue(_value) {
        storedData = _value;
        userData[msg.sender] = _value;
        emit DataStored(msg.sender, _value);
    }
    
    /**
     * @dev Retrieve the stored value
     * @return The stored value
     */
    function get() public view returns (uint256) {
        return storedData;
    }
    
    /**
     * @dev Get user's stored data
     * @param _user The user address
     * @return The user's stored value
     */
    function getUserData(address _user) public view returns (uint256) {
        return userData[_user];
    }
    
    /**
     * @dev Transfer ownership to a new address
     * @param _newOwner The new owner address
     */
    function transferOwnership(address _newOwner) public onlyOwner {
        require(_newOwner != address(0), "New owner cannot be zero address");
        address oldOwner = owner;
        owner = _newOwner;
        emit OwnershipTransferred(oldOwner, _newOwner);
    }
    
    /**
     * @dev Emergency function to reset data (owner only)
     */
    function emergencyReset() public onlyOwner {
        storedData = 0;
        emit DataStored(msg.sender, 0);
    }
    
    /**
     * @dev Fallback function
     */
    fallback() external payable {
        revert("Function not found");
    }
    
    /**
     * @dev Receive function
     */
    receive() external payable {
        // Accept ETH
    }
} 