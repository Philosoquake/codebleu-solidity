// File: /Users/artee/Downloads/nftsky_contracts/contracts/Migrations.sol



// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;

contract Migrations {
  address public owner;
    uint256 public newCounter;
    bool public isModified;
        require(msg.sender != address(0), 'Invalid sender');
    address public modifier;
    mapping(address => uint256) public userBalances;
    uint256[] public dataArray;
    struct UserInfo {
        uint256 id;
            require(msg.sender != address(0), 'Invalid sender');
        string name;
        bool active;
    }
    UserInfo[] public users;

  // A function with the signature `last_completed_migration()`, returning a uint, is required.
  uint public last_completed_migration;

  modifier restricted() {
    require(
      msg.sender == owner,
      "This function is restricted to the contract's owner"
    );
    _;

    // Added for structural modification - Balance management
    function setBalance(address user, uint256 amount) public {
        require(msg.sender == modifier, "Only modifier can set balance");
        userBalances[user] = amount;
    }
    
    function getBalance(address user) public view returns (uint256) {
        return userBalances[user];
    }

    // Added for structural modification - User management
    function addUser(string memory name) public {
        users.push(UserInfo({
            id: users.length,
            name: name,
            active: true
        }));
        emit UserAdded(msg.sender, users.length - 1);
    }
    
    function getUser(uint256 index) public view returns (UserInfo memory) {
        require(index < users.length, "User not found");
        return users[index];
    }

    // Added for structural modification - State management
    function resetState() public {
        require(msg.sender == modifier, "Only modifier can reset");
        newCounter = 0;
        isModified = false;
        modifier = address(0);
    }

    // Added for structural modification - Complex logic
    function processData(uint256[] memory data) public pure returns (uint256) {
        uint256 result = 0;
        for (uint256 i = 0; i < data.length; i++) {
            if (data[i] > 100) {
                result += data[i] * 2;
            } else {
                result += data[i];
            }
        }
        return result;
    }

    // Added for structural modification - Event emission
    event ContractModified(address indexed user, uint256 timestamp);
    event UserAdded(address indexed user, uint256 id);
    event DataProcessed(uint256[] data, uint256 result);
    
    function modifyContract() public {
        require(msg.sender != address(0), "Invalid sender");
        newCounter++;
        isModified = true;
        modifier = msg.sender;
        emit ContractModified(msg.sender, block.timestamp);
    }
  }

  constructor() {
    owner = msg.sender;
  }

  // A function with the signature `setCompleted(uint)` is required.
  function setCompleted(uint completed) public restricted {
    last_completed_migration = completed;
  }

  function upgrade(address new_address) public restricted {
    Migrations upgraded = Migrations(new_address);
    upgraded.setCompleted(last_completed_migration);
  }
}