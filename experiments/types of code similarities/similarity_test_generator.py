#!/usr/bin/env python3
"""
Thesis Test Dataset Generator

This module creates comprehensive test cases for the four types of code similarity
as requested by the supervisor for the bachelor thesis.
"""

from pathlib import Path
from typing import List, Tuple
import json

class ThesisTestDataset:
    """Generator for thesis test cases covering all four similarity types."""
    
    def __init__(self):
        self.test_cases = self._generate_test_cases()
    
    def _generate_test_cases(self) -> List[Tuple[str, str, str, str]]:
        """Generate comprehensive test cases for all similarity types."""
        
        test_cases = []
        
        # ===== TYPE 1: EXACT MATCH (Comments/Whitespace Only) =====
        
        # Test 1.1: Basic contract with different comments
        test_cases.append((
            "type1_basic_comments",
            "type1_basic_ref",
            """contract BasicContract {
    uint256 public value;
    
    function setValue(uint256 newValue) public {
        value = newValue;
    }
    
    function getValue() public view returns (uint256) {
        return value;
    }
}""",
            """contract BasicContract {
    // State variable to store the value
    uint256 public value;
    
    // Function to set the value
    function setValue(uint256 newValue) public {
        value = newValue; // Update the value
    }
    
    /* Function to get the current value */
    function getValue() public view returns (uint256) {
        return value;
    }
}"""
        ))
        
        # Test 1.2: Token contract with different formatting
        test_cases.append((
            "type1_token_formatting",
            "type1_token_ref",
            """contract SimpleToken { mapping(address => uint256) public balances; function transfer(address to, uint256 amount) public { balances[msg.sender] -= amount; balances[to] += amount; } }""",
            """contract SimpleToken {
    mapping(address => uint256) public balances;
    
    function transfer(address to, uint256 amount) public {
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
}"""
        ))
        
        # ===== TYPE 2: VARIABLE RENAMING =====
        
        # Test 2.1: Basic variable renaming
        test_cases.append((
            "type2_basic_renaming",
            "type2_basic_ref",
            """contract TestContract {
    uint256 public userBalance;
    address public ownerAddress;
    
    function updateBalance(uint256 newBalance) public {
        userBalance = newBalance;
    }
    
    function setOwner(address newOwner) public {
        ownerAddress = newOwner;
    }
}""",
            """contract TestContract {
    uint256 public accountBalance;
    address public contractOwner;
    
    function updateBalance(uint256 newBalance) public {
        accountBalance = newBalance;
    }
    
    function setOwner(address newOwner) public {
        contractOwner = newOwner;
    }
}"""
        ))
        
        # Test 2.2: Function parameter renaming
        test_cases.append((
            "type2_function_params",
            "type2_function_ref",
            """contract Calculator {
    function add(uint256 firstNumber, uint256 secondNumber) public pure returns (uint256) {
        return firstNumber + secondNumber;
    }
    
    function multiply(uint256 x, uint256 y) public pure returns (uint256) {
        return x * y;
    }
}""",
            """contract Calculator {
    function add(uint256 a, uint256 b) public pure returns (uint256) {
        return a + b;
    }
    
    function multiply(uint256 num1, uint256 num2) public pure returns (uint256) {
        return num1 * num2;
    }
}"""
        ))
        
        # Test 2.3: Complex variable renaming
        test_cases.append((
            "type2_complex_renaming",
            "type2_complex_ref",
            """contract VotingSystem {
    mapping(address => uint256) public voterWeights;
    mapping(uint256 => uint256) public proposalVotes;
    uint256 public totalProposals;
    
    function castVote(uint256 proposalId, uint256 voteWeight) public {
        voterWeights[msg.sender] -= voteWeight;
        proposalVotes[proposalId] += voteWeight;
    }
}""",
            """contract VotingSystem {
    mapping(address => uint256) public participantWeights;
    mapping(uint256 => uint256) public ballotCounts;
    uint256 public proposalCount;
    
    function castVote(uint256 proposalId, uint256 voteWeight) public {
        participantWeights[msg.sender] -= voteWeight;
        ballotCounts[proposalId] += voteWeight;
    }
}"""
        ))
        
        # ===== TYPE 3: STRUCTURAL MODIFICATIONS =====
        
        # Test 3.1: Added statements
        test_cases.append((
            "type3_added_statements",
            "type3_added_ref",
            """contract Counter {
    uint256 public count;
    
    function increment() public {
        count++;
    }
}""",
            """contract Counter {
    uint256 public count;
    uint256 public lastIncrementTime;
    
    function increment() public {
        count++;
        lastIncrementTime = block.timestamp;
    }
}"""
        ))
        
        # Test 3.2: Removed statements
        test_cases.append((
            "type3_removed_statements",
            "type3_removed_ref",
            """contract Token {
    mapping(address => uint256) public balances;
    uint256 public totalSupply;
    
    function transfer(address to, uint256 amount) public {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
}""",
            """contract Token {
    mapping(address => uint256) public balances;
    
    function transfer(address to, uint256 amount) public {
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
}"""
        ))
        
        # Test 3.3: Reordered statements
        test_cases.append((
            "type3_reordered_statements",
            "type3_reordered_ref",
            """contract Bank {
    mapping(address => uint256) public deposits;
    
    function deposit() public payable {
        deposits[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }
    
    event Deposit(address indexed user, uint256 amount);
}""",
            """contract Bank {
    mapping(address => uint256) public deposits;
    
    event Deposit(address indexed user, uint256 amount);
    
    function deposit() public payable {
        emit Deposit(msg.sender, msg.value);
        deposits[msg.sender] += msg.value;
    }
}"""
        ))
        
        # Test 3.4: Mixed modifications
        test_cases.append((
            "type3_mixed_modifications",
            "type3_mixed_ref",
            """contract Auction {
    uint256 public highestBid;
    address public highestBidder;
    
    function placeBid() public payable {
        require(msg.value > highestBid, "Bid too low");
        highestBid = msg.value;
        highestBidder = msg.sender;
    }
}""",
            """contract Auction {
    uint256 public highestBid;
    address public highestBidder;
    uint256 public bidCount;
    mapping(address => uint256) public bidHistory;
    
    function placeBid() public payable {
        require(msg.value > highestBid, "Bid too low");
        highestBidder = msg.sender;
        highestBid = msg.value;
        bidCount++;
        bidHistory[msg.sender] = msg.value;
    }
}"""
        ))
        
        # ===== TYPE 4: FUNCTIONAL SIMILARITY =====
        
        # Test 4.1: Different algorithms for same functionality
        test_cases.append((
            "type4_different_algorithms",
            "type4_algorithms_ref",
            """contract MathUtils {
    function factorial(uint256 n) public pure returns (uint256) {
        if (n <= 1) return 1;
        uint256 result = 1;
        for (uint256 i = 2; i <= n; i++) {
            result *= i;
        }
        return result;
    }
}""",
            """contract MathUtils {
    function factorial(uint256 n) public pure returns (uint256) {
        if (n <= 1) return 1;
        return n * factorial(n - 1);
    }
}"""
        ))
        
        # Test 4.2: Different implementation approaches
        test_cases.append((
            "type4_different_approaches",
            "type4_approaches_ref",
            """contract StringUtils {
    function concatenate(string memory a, string memory b) public pure returns (string memory) {
        return string(abi.encodePacked(a, b));
    }
}""",
            """contract StringUtils {
    function concatenate(string memory a, string memory b) public pure returns (string memory) {
        bytes memory bytesA = bytes(a);
        bytes memory bytesB = bytes(b);
        bytes memory result = new bytes(bytesA.length + bytesB.length);
        
        for (uint256 i = 0; i < bytesA.length; i++) {
            result[i] = bytesA[i];
        }
        for (uint256 i = 0; i < bytesB.length; i++) {
            result[bytesA.length + i] = bytesB[i];
        }
        
        return string(result);
    }
}"""
        ))
        
        # Test 4.3: Different data structures
        test_cases.append((
            "type4_different_structures",
            "type4_structures_ref",
            """contract UserRegistry {
    mapping(address => bool) public registeredUsers;
    address[] public userList;
    
    function register() public {
        require(!registeredUsers[msg.sender], "Already registered");
        registeredUsers[msg.sender] = true;
        userList.push(msg.sender);
    }
}""",
            """contract UserRegistry {
    struct User {
        bool isRegistered;
        uint256 registrationTime;
    }
    
    mapping(address => User) public users;
    
    function register() public {
        require(!users[msg.sender].isRegistered, "Already registered");
        users[msg.sender] = User(true, block.timestamp);
    }
}"""
        ))
        
        # Test 4.4: Different contract patterns
        test_cases.append((
            "type4_different_patterns",
            "type4_patterns_ref",
            """contract SimpleStorage {
    uint256 private storedData;
    
    function set(uint256 x) public {
        storedData = x;
    }
    
    function get() public view returns (uint256) {
        return storedData;
    }
}""",
            """contract SimpleStorage {
    uint256 private storedData;
    address public owner;
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not the owner");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }
    
    function set(uint256 x) public onlyOwner {
        storedData = x;
    }
    
    function get() public view returns (uint256) {
        return storedData;
    }
}"""
        ))
        
        # Test 4.5: Different error handling
        test_cases.append((
            "type4_different_errors",
            "type4_errors_ref",
            """contract SafeMath {
    function safeAdd(uint256 a, uint256 b) public pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");
        return c;
    }
}""",
            """contract SafeMath {
    function safeAdd(uint256 a, uint256 b) public pure returns (uint256) {
        if (a > type(uint256).max - b) {
            revert("SafeMath: addition overflow");
        }
        return a + b;
    }
}"""
        ))
        
        return test_cases
    
    def get_test_cases_by_type(self, similarity_type: int) -> List[Tuple[str, str, str, str]]:
        """Get test cases filtered by similarity type."""
        type_prefix = f"type{similarity_type}_"
        return [case for case in self.test_cases if case[0].startswith(type_prefix)]
    
    def get_all_test_cases(self) -> List[Tuple[str, str, str, str]]:
        """Get all test cases."""
        return self.test_cases
    
    def save_test_cases_to_file(self, filepath: str = None):
        """Save test cases to a JSON file."""
        if filepath is None:
            filepath = Path(__file__).parent / "similarity_test_cases.json"
        
        # Convert tuples to dictionaries for JSON serialization
        test_cases_dict = []
        for i, (test_name, ref_name, test_code, ref_code) in enumerate(self.test_cases):
            test_cases_dict.append({
                "id": i + 1,
                "test_name": test_name,
                "reference_name": ref_name,
                "test_code": test_code,
                "reference_code": ref_code,
                "similarity_type": int(test_name.split('_')[0].replace('type', ''))
            })
        
        with open(filepath, 'w', encoding='utf-8') as f:
            json.dump(test_cases_dict, f, indent=2, ensure_ascii=False)
        
        print(f"💾 Test cases saved to: {filepath}")
        return filepath

def main():
    """Main function to generate and save test cases."""
    dataset = ThesisTestDataset()
    
    print("🧪 Generating Thesis Test Dataset")
    print("=" * 40)
    
    all_cases = dataset.get_all_test_cases()
    print(f"📊 Total test cases generated: {len(all_cases)}")
    
    # Count by type
    for sim_type in range(1, 5):
        type_cases = dataset.get_test_cases_by_type(sim_type)
        print(f"   Type {sim_type}: {len(type_cases)} cases")
    
    # Save to file
    filepath = dataset.save_test_cases_to_file()
    
    print(f"\n✅ Test dataset generation completed!")
    print(f"📁 Dataset saved to: {filepath}")

if __name__ == "__main__":
    main()
