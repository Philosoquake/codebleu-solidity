#!/usr/bin/env python3
"""
Extend Validation Dataset for Bachelor Thesis
============================================

This script helps create comprehensive test cases for "Extending CodeBLEU for Solidity Smart Contracts"
thesis validation.
"""

import os
from pathlib import Path

def create_syntax_focused_tests():
    """Create syntax-focused test cases for AST matching."""
    
    tests = {
        "syntax_inheritance.sol": """
pragma solidity ^0.8.0;

contract Base {
    uint public value;
    
    function setValue(uint _value) public virtual {
        value = _value;
    }
}

contract Derived is Base {
    function setValue(uint _value) public override {
        value = _value * 2;
    }
}
""",
        
        "syntax_inheritance_ref.sol": """
pragma solidity ^0.8.0;

contract Parent {
    uint public data;
    
    function updateData(uint _data) public virtual {
        data = _data;
    }
}

contract Child is Parent {
    function updateData(uint _data) public override {
        data = _data * 2;
    }
}
""",
        
        "syntax_events.sol": """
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
""",
        
        "syntax_events_ref.sol": """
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
"""
    }
    
    return tests

def create_dataflow_focused_tests():
    """Create dataflow-focused test cases for DFG matching."""
    
    tests = {
        "dataflow_complex.sol": """
pragma solidity ^0.8.0;

contract ComplexDataFlow {
    uint public result;
    
    function calculate(uint a, uint b, uint c) public {
        uint temp1 = a + b;
        uint temp2 = temp1 * c;
        uint temp3 = temp2 / 2;
        result = temp3 + 10;
    }
}
""",
        
        "dataflow_complex_ref.sol": """
pragma solidity ^0.8.0;

contract ComplexFlow {
    uint public output;
    
    function compute(uint x, uint y, uint z) public {
        uint sum = x + y;
        uint product = sum * z;
        uint half = product / 2;
        output = half + 10;
    }
}
""",
        
        "dataflow_state.sol": """
pragma solidity ^0.8.0;

contract StateDataFlow {
    mapping(address => uint) public balances;
    mapping(address => mapping(address => uint)) public allowances;
    
    function transfer(address to, uint amount) public {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
    }
    
    function approve(address spender, uint amount) public {
        allowances[msg.sender][spender] = amount;
    }
}
""",
        
        "dataflow_state_ref.sol": """
pragma solidity ^0.8.0;

contract StateFlow {
    mapping(address => uint) public accounts;
    mapping(address => mapping(address => uint)) public permissions;
    
    function send(address recipient, uint value) public {
        require(accounts[msg.sender] >= value, "Not enough funds");
        accounts[msg.sender] -= value;
        accounts[recipient] += value;
    }
    
    function authorize(address delegate, uint value) public {
        permissions[msg.sender][delegate] = value;
    }
}
"""
    }
    
    return tests

def create_token_contract_tests():
    """Create token contract test cases."""
    
    tests = {
        "token_erc20.sol": """
pragma solidity ^0.8.0;

contract ERC20Token {
    string public name = "Test Token";
    string public symbol = "TEST";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    
    constructor(uint256 initialSupply) {
        totalSupply = initialSupply;
        balanceOf[msg.sender] = initialSupply;
    }
    
    function transfer(address to, uint256 amount) public returns (bool) {
        require(balanceOf[msg.sender] >= amount, "Insufficient balance");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }
    
    function approve(address spender, uint256 amount) public returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }
}
""",
        
        "token_erc20_ref.sol": """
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
"""
    }
    
    return tests

def create_complex_contract_tests():
    """Create complex contract test cases."""
    
    tests = {
        "complex_multicontract.sol": """
pragma solidity ^0.8.0;

contract Library {
    function safeAdd(uint a, uint b) public pure returns (uint) {
        require(a + b >= a, "Overflow");
        return a + b;
    }
}

contract ComplexContract {
    Library public lib;
    
    constructor(address libraryAddress) {
        lib = Library(libraryAddress);
    }
    
    function complexCalculation(uint a, uint b, uint c) public view returns (uint) {
        uint result = lib.safeAdd(a, b);
        result = lib.safeAdd(result, c);
        return result;
    }
}
""",
        
        "complex_multicontract_ref.sol": """
pragma solidity ^0.8.0;

contract MathLib {
    function add(uint x, uint y) public pure returns (uint) {
        require(x + y >= x, "Overflow detected");
        return x + y;
    }
}

contract AdvancedContract {
    MathLib public math;
    
    constructor(address mathAddress) {
        math = MathLib(mathAddress);
    }
    
    function advancedCalculation(uint x, uint y, uint z) public view returns (uint) {
        uint sum = math.add(x, y);
        sum = math.add(sum, z);
        return sum;
    }
}
"""
    }
    
    return tests

def main():
    """Create comprehensive validation dataset."""
    
    validation_dir = Path("validation_dataset")
    validation_dir.mkdir(exist_ok=True)
    
    print("🔧 Creating Comprehensive Validation Dataset for Bachelor Thesis")
    print("=" * 70)
    
    # Create syntax-focused tests
    print("\n📝 Creating syntax-focused test cases...")
    syntax_tests = create_syntax_focused_tests()
    for filename, content in syntax_tests.items():
        file_path = validation_dir / filename
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content.strip())
        print(f"  ✅ Created: {filename}")
    
    # Create dataflow-focused tests
    print("\n🔄 Creating dataflow-focused test cases...")
    dataflow_tests = create_dataflow_focused_tests()
    for filename, content in dataflow_tests.items():
        file_path = validation_dir / filename
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content.strip())
        print(f"  ✅ Created: {filename}")
    
    # Create token contract tests
    print("\n🪙 Creating token contract test cases...")
    token_tests = create_token_contract_tests()
    for filename, content in token_tests.items():
        file_path = validation_dir / filename
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content.strip())
        print(f"  ✅ Created: {filename}")
    
    # Create complex contract tests
    print("\n🏗️ Creating complex contract test cases...")
    complex_tests = create_complex_contract_tests()
    for filename, content in complex_tests.items():
        file_path = validation_dir / filename
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content.strip())
        print(f"  ✅ Created: {filename}")
    
    print(f"\n🎉 Created {len(syntax_tests) + len(dataflow_tests) + len(token_tests) + len(complex_tests)} new test files!")
    
    print("\n📋 Next Steps for Your Thesis:")
    print("1. Run comprehensive validation: python run_validation.py")
    print("2. Test against all dataset categories:")
    print("   - basic_contracts/ (4 files)")
    print("   - advanced_contracts/ (2 files)")
    print("   - complex_contracts/ (3 files)")
    print("   - token_contracts/ (2 files)")
    print("   - section_3_tests/ (2 files)")
    print("3. Analyze results for syntax and dataflow improvements")
    print("4. Document findings in your thesis")

if __name__ == "__main__":
    main() 