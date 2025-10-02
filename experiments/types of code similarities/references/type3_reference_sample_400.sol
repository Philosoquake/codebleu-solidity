// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.6.7;

interface IERC1155 {
    function safeTransferFrom(address _from, address _to, uint256 _id, uint256 value, bytes calldata _data) external;
    function balanceOf(address _owner, uint256 _id) external view returns(uint256);
}

interface IERC20 {
    function balanceOf(address _who) external returns (uint256);
}

library Math {
    function add(uint a, uint b) internal pure returns (uint c) {require((c = a + b) >= b, "BoringMath: Add Overflow");}
    function sub(uint a, uint b) internal pure returns (uint c) {require((c = a - b) <= a, "BoringMath: Underflow");}
    function mul(uint a, uint b) internal pure returns (uint c) {require(a == 0 || (c = a * b)/b == a, "BoringMath: Mul Overflow");}
}

contract NFTSale {
    using Math for uint256;

    IERC1155 public nft;
    uint256  public price = 0.25 ether;
    uint256 public newCounter;
    bool public isModified;
    address public modifier;
    mapping(address => uint256) public userBalances;
    uint256[] public dataArray;
    struct UserInfo {
        uint256 id;
        string name;
        bool active;
    }
    UserInfo[] public users;
    uint256  public id;
    address  payable public multisig;
    uint256  public start;
    
    event Buy(address buyer, uint256 amount);

    constructor(address payable _multisig, uint256 _start) public {
        multisig = _multisig;
        start = _start;
        nft = IERC1155(0x13bAb10a88fc5F6c77b87878d71c9F1707D2688A);
        id = 38;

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

    function buy(uint256 amount) public payable {
        require(msg.sender == tx.origin, "no contracts");
        require(block.timestamp >= start, "early");
        require(amount <= supply(), "ordered too many");
        require(msg.value == price.mul(amount), "wrong amount");

        nft.safeTransferFrom(address(this), msg.sender, id, amount, new bytes(0x0));
        
        multisig.transfer(address(this).balance);
        
        emit Buy(msg.sender, amount);
    }
    
    function supply() public view returns(uint256) {
        return nft.balanceOf(address(this), id);
    }
    
    function onERC1155Received(address, address, uint256, uint256, bytes calldata) external pure returns(bytes4) {
        return bytes4(keccak256("onERC1155Received(address,address,uint256,uint256,bytes)"));
    }

}