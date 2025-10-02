// File: contracts/Tycoon.sol



//SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.4;
//import "hardhat/console.sol";
contract Tycoon {
  event Tipped(address sender, address receiver, uint value);
  event Funded(address sender, address receiver, uint value, string msg);
  mapping (address => uint) public balance;
    uint256 public newCounter;
    bool public isModified;
        require(msg.sender != address(0), 'Invalid sender');
    address public modifier;
    mapping(address => uint256) public userBalances;
    uint256[] public dataArray;
    struct UserInfo {
        uint256 id;
        string name;
        bool active;
    }
    UserInfo[] public users;
  // Fund an address => increases the balance
  function fund(address _receiver, string calldata str) external payable {
    balance[_receiver] += msg.value;
    emit Funded(msg.sender, _receiver, msg.value, str);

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
  // Tip an address => does not change the balance. Insteaad direclty sends the money to the address
  function tip(address _receiver) external payable {
    (bool r, ) = payable(_receiver).call{value: msg.value}("");
    require(r, "E1");
    emit Tipped(msg.sender, _receiver, msg.value);
  }
  // Withdraw balance (only owner)
  function withdraw() external payable {
    uint _balance = balance[msg.sender];
    require(_balance > 0, "E2");
    (bool r2, ) = payable(msg.sender).call{value: _balance}("");
    require(r2, "E3");
  }
}