#!/usr/bin/env python3
"""
Contract Reference Generator for CodeBLEU-Solidity Evaluation

This module generates 4 types of similarity references for each verified contract
in the dataset to create systematic, realistic test cases for thesis evaluation.

Types of References Generated:
- Type 1: Exact match with comments/whitespace changes
- Type 2: Variable renaming (same structure, different variable names)
- Type 3: Structural modifications (added/removed/reordered functions)
- Type 4: Functional similarity (different contracts with similar functionality)

This replaces the previous random pairing approach with systematic reference generation.
"""

import os
import re
import json
import random
from pathlib import Path
from typing import List, Dict, Tuple, Any
from datetime import datetime

class ContractReferenceGenerator:
    """
    Generates similarity references for verified Solidity contracts.
    
    This class creates systematic test cases by generating 4 types of references
    for each contract in the dataset, ensuring realistic similarity scores
    for thesis evaluation.
    """
    
    def __init__(self, dataset_path: str = "../dataset"):
        """Initialize the reference generator with dataset path."""
        self.dataset_path = Path(dataset_path)
        self.references = []
        
        # Variable name mappings for Type 2 (Variable Renaming)
        self.variable_mappings = {
            'owner': ['admin', 'manager', 'controller'],
            'value': ['amount', 'balance', 'quantity'],
            'user': ['account', 'address', 'recipient'],
            'token': ['coin', 'currency', 'asset'],
            'balance': ['amount', 'total', 'supply'],
            'address': ['account', 'wallet', 'user'],
            'amount': ['value', 'quantity', 'total'],
            'sender': ['from', 'caller', 'origin'],
            'recipient': ['to', 'destination', 'target'],
            'contract': ['agreement', 'protocol', 'system']
        }
        
        # Common function names for structural modifications
        self.common_functions = [
            'transfer', 'approve', 'mint', 'burn', 'pause', 'unpause',
            'setOwner', 'setValue', 'getValue', 'deposit', 'withdraw',
            'balanceOf', 'totalSupply', 'allowance', 'transferFrom'
        ]
    
    def load_contracts(self) -> Dict[str, List[Tuple[str, str]]]:
        """
        Load all contracts from the dataset organized by category.
        
        Returns:
            Dictionary mapping category names to lists of (filename, content) tuples
        """
        contracts = {}
        
        for category_dir in self.dataset_path.iterdir():
            if category_dir.is_dir() and category_dir.name != 'section_3_tests':
                category_name = category_dir.name
                contracts[category_name] = []
                
                for sol_file in category_dir.glob("*.sol"):
                    try:
                        with open(sol_file, 'r', encoding='utf-8') as f:
                            content = f.read().strip()
                            if content and len(content) > 100:  # Skip empty or very short files
                                contracts[category_name].append((sol_file.name, content))
                    except Exception as e:
                        print(f"Warning: Could not read {sol_file}: {e}")
        
        return contracts
    
    def generate_type1_reference(self, original_content: str, filename: str) -> str:
        """
        Generate Type 1 reference: Exact match with comments/whitespace changes.
        
        Args:
            original_content: Original contract content
            filename: Original filename
            
        Returns:
            Modified contract with comments and whitespace changes
        """
        # Add some comments
        comments = [
            "// Modified for testing",
            "// CodeBLEU evaluation reference",
            "/* This is a test reference */",
            "// Similarity Type 1 test case"
        ]
        
        # Add random comments at various positions
        lines = original_content.split('\n')
        modified_lines = []
        
        for i, line in enumerate(lines):
            modified_lines.append(line)
            
            # Add comment after every 10-15 lines
            if i % random.randint(10, 15) == 0 and line.strip():
                comment = random.choice(comments)
                modified_lines.append(f"    {comment}")
        
        return '\n'.join(modified_lines)
    
    def generate_type2_reference(self, original_content: str, filename: str) -> str:
        """
        Generate Type 2 reference: Variable renaming.
        
        Args:
            original_content: Original contract content
            filename: Original filename
            
        Returns:
            Modified contract with renamed variables
        """
        modified_content = original_content
        
        # Apply variable renamings
        for original_var, alternatives in self.variable_mappings.items():
            if original_var in modified_content:
                new_var = random.choice(alternatives)
                # Use word boundaries to avoid partial replacements
                pattern = r'\b' + re.escape(original_var) + r'\b'
                modified_content = re.sub(pattern, new_var, modified_content)
        
        return modified_content
    
    def generate_type3_reference(self, original_content: str, filename: str) -> str:
        """
        Generate Type 3 reference: Structural modifications.
        
        Args:
            original_content: Original contract content
            filename: Original filename
            
        Returns:
            Modified contract with structural changes
        """
        lines = original_content.split('\n')
        
        # Find contract/function boundaries
        contract_start = -1
        contract_end = -1
        function_positions = []
        state_variables = []
        
        for i, line in enumerate(lines):
            if 'contract ' in line and contract_start == -1:
                contract_start = i
            elif contract_start != -1 and line.strip() == '}' and i > contract_start:
                contract_end = i
                break
            elif 'function ' in line and contract_start != -1:
                function_positions.append(i)
            elif contract_start != -1 and self._is_state_variable(line):
                state_variables.append(i)
        
        if contract_start == -1 or contract_end == -1:
            return original_content  # Can't modify, return original
        
        # Apply multiple structural modifications
        modified_lines = lines.copy()
        
        # 1. Add new state variables (significant structural change)
        if state_variables:
            # Add after the first state variable
            insert_pos = state_variables[0] + 1
            new_state_vars = [
                "    uint256 public newCounter;",
                "    bool public isModified;",
                "    address public modifier;",
                "    mapping(address => uint256) public userBalances;",
                "    uint256[] public dataArray;",
                "    struct UserInfo {",
                "        uint256 id;",
                "        string name;",
                "        bool active;",
                "    }",
                "    UserInfo[] public users;"
            ]
            for j, var in enumerate(new_state_vars):
                modified_lines.insert(insert_pos + j, var)
            contract_end += len(new_state_vars)  # Adjust end position
        
        # 2. Add multiple substantial functions
        substantial_functions = [
            '''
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
    }''',
            '''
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
    }''',
            '''
    // Added for structural modification - State management
    function resetState() public {
        require(msg.sender == modifier, "Only modifier can reset");
        newCounter = 0;
        isModified = false;
        modifier = address(0);
    }''',
            '''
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
    }''',
            '''
    // Added for structural modification - Balance management
    function setBalance(address user, uint256 amount) public {
        require(msg.sender == modifier, "Only modifier can set balance");
        userBalances[user] = amount;
    }
    
    function getBalance(address user) public view returns (uint256) {
        return userBalances[user];
    }'''
        ]
        
        # Insert functions before the closing brace
        for func in substantial_functions:
            modified_lines.insert(contract_end, func)
        
        # 3. Modify existing functions (add require statements, events, etc.)
        modified_lines = self._add_structural_modifications_to_functions(modified_lines, function_positions)
        
        return '\n'.join(modified_lines)
    
    def _is_state_variable(self, line: str) -> bool:
        """Check if line declares a state variable."""
        line = line.strip()
        if not line or line.startswith('//') or line.startswith('/*'):
            return False
        
        # Common state variable patterns
        state_patterns = [
            r'^\s*(uint256|uint|int|bool|address|string|bytes|mapping)\s+',
            r'^\s*(public|private|internal|external)\s+(uint256|uint|int|bool|address|string|bytes|mapping)\s+',
            r'^\s*(uint256|uint|int|bool|address|string|bytes|mapping)\s+(public|private|internal|external)\s+'
        ]
        
        for pattern in state_patterns:
            if re.match(pattern, line):
                return True
        return False
    
    def _add_structural_modifications_to_functions(self, lines: List[str], function_positions: List[int]) -> List[str]:
        """Add structural modifications to existing functions."""
        if not function_positions:
            return lines
        
        modified_lines = lines.copy()
        
        # Add modifications to the first few functions
        for i, func_pos in enumerate(function_positions[:2]):  # Modify first 2 functions
            # Find the end of this function
            func_end = self._find_function_end(modified_lines, func_pos)
            if func_end > func_pos:
                # Add a require statement at the beginning of the function
                func_start = func_pos
                indent = self._get_indentation(modified_lines[func_start])
                
                require_statement = f"{indent}    require(msg.sender != address(0), 'Invalid sender');"
                modified_lines.insert(func_start + 1, require_statement)
        
        return modified_lines
    
    def _find_function_end(self, lines: List[str], start_pos: int) -> int:
        """Find the end position of a function starting at start_pos."""
        brace_count = 0
        in_function = False
        
        for i in range(start_pos, len(lines)):
            line = lines[i].strip()
            if '{' in line:
                brace_count += line.count('{')
                in_function = True
            if '}' in line:
                brace_count -= line.count('}')
                if in_function and brace_count == 0:
                    return i
        return start_pos
    
    def _get_indentation(self, line: str) -> str:
        """Get the indentation of a line."""
        return line[:len(line) - len(line.lstrip())]
    
    def generate_type4_reference(self, original_content: str, filename: str, 
                              all_contracts: Dict[str, List[Tuple[str, str]]]) -> str:
        """
        Generate Type 4 reference: Functional similarity from different category.
        
        Args:
            original_content: Original contract content
            filename: Original filename
            all_contracts: All contracts organized by category
            
        Returns:
            Contract from different category with similar functionality
        """
        # Find a contract from a different category
        current_category = None
        for category, contracts in all_contracts.items():
            for contract_filename, _ in contracts:
                if contract_filename == filename:
                    current_category = category
                    break
            if current_category:
                break
        
        if not current_category:
            return original_content
        
        # Get contracts from different categories
        other_categories = [cat for cat in all_contracts.keys() if cat != current_category]
        if not other_categories:
            return original_content
        
        target_category = random.choice(other_categories)
        target_contracts = all_contracts[target_category]
        
        if target_contracts:
            _, target_content = random.choice(target_contracts)
            return target_content
        
        return original_content
    
    def generate_all_references(self, save_files: bool = True) -> List[Dict[str, Any]]:
        """
        Generate all references for all contracts in the dataset.
        
        Args:
            save_files: Whether to save reference files to disk for inspection
        
        Returns:
            List of reference test cases with metadata
        """
        print("Loading contracts from dataset...")
        contracts = self.load_contracts()
        
        total_contracts = sum(len(contracts[cat]) for cat in contracts)
        print(f" Found {total_contracts} contracts across {len(contracts)} categories")
        
        references = []
        reference_id = 1
        
        # Create references directory if saving files
        if save_files:
            references_dir = Path("references")
            references_dir.mkdir(exist_ok=True)
            print(f" Saving reference files to: {references_dir.absolute()}")
        
        for category, contract_list in contracts.items():
            print(f"Processing {category}: {len(contract_list)} contracts")
            
            for filename, content in contract_list:
                # Skip very large contracts (>2000 lines) for performance
                if len(content.split('\n')) > 2000:
                    print(f"  Skipping {filename} (too large)")
                    continue
                
                # Generate Type 1: Exact match with comments/whitespace
                type1_content = self.generate_type1_reference(content, filename)
                type1_filename = f'type1_reference_{filename}'
                
                # Save reference file if requested
                if save_files:
                    reference_file = references_dir / type1_filename
                    with open(reference_file, 'w', encoding='utf-8') as f:
                        f.write(type1_content)
                
                references.append({
                    'id': reference_id,
                    'test_name': type1_filename,
                    'reference_name': filename,
                    'test_code': type1_content,
                    'reference_code': content,
                    'similarity_type': 1,
                    'category': category,
                    'original_file': filename
                })
                reference_id += 1
                
                # Generate Type 2: Variable renaming
                type2_content = self.generate_type2_reference(content, filename)
                type2_filename = f'type2_reference_{filename}'
                
                # Save reference file if requested
                if save_files:
                    reference_file = references_dir / type2_filename
                    with open(reference_file, 'w', encoding='utf-8') as f:
                        f.write(type2_content)
                
                references.append({
                    'id': reference_id,
                    'test_name': type2_filename,
                    'reference_name': filename,
                    'test_code': type2_content,
                    'reference_code': content,
                    'similarity_type': 2,
                    'category': category,
                    'original_file': filename
                })
                reference_id += 1
                
                # Generate Type 3: Structural modifications
                type3_content = self.generate_type3_reference(content, filename)
                type3_filename = f'type3_reference_{filename}'
                
                # Save reference file if requested
                if save_files:
                    reference_file = references_dir / type3_filename
                    with open(reference_file, 'w', encoding='utf-8') as f:
                        f.write(type3_content)
                
                references.append({
                    'id': reference_id,
                    'test_name': type3_filename,
                    'reference_name': filename,
                    'test_code': type3_content,
                    'reference_code': content,
                    'similarity_type': 3,
                    'category': category,
                    'original_file': filename
                })
                reference_id += 1
                
                # Generate Type 4: Functional similarity (cross-category)
                type4_content = self.generate_type4_reference(content, filename, contracts)
                type4_filename = f'type4_reference_{filename}'
                
                # Save reference file if requested
                if save_files:
                    reference_file = references_dir / type4_filename
                    with open(reference_file, 'w', encoding='utf-8') as f:
                        f.write(type4_content)
                
                references.append({
                    'id': reference_id,
                    'test_name': type4_filename,
                    'reference_name': filename,
                    'test_code': type4_content,
                    'reference_code': content,
                    'similarity_type': 4,
                    'category': category,
                    'original_file': filename
                })
                reference_id += 1
        
        print(f" Generated {len(references)} references from {total_contracts} contracts")
        return references
    
    def save_references(self, references: List[Dict[str, Any]], output_file: str = "test_data/contract_references.json"):
        """Save generated references to JSON file."""
        # Ensure test_data directory exists
        test_data_dir = Path("test_data")
        test_data_dir.mkdir(exist_ok=True)
        
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        output_path = test_data_dir / "evaluation_test_cases.json"
        
        with open(output_path, 'w') as f:
            json.dump(references, f, indent=2)
        
        print(f" References saved to: {output_path}")
        return output_path

def main():
    """Main function for testing the reference generator."""
    generator = ContractReferenceGenerator()
    
    print(" Contract Reference Generator for CodeBLEU-Solidity")
    print("=" * 60)
    
    references = generator.generate_all_references()
    
    if references:
        output_file = generator.save_references(references)
        
        # Print summary
        type_counts = {}
        for reference in references:
            sim_type = reference['similarity_type']
            type_counts[sim_type] = type_counts.get(sim_type, 0) + 1
        
        print(f"\n Reference Summary:")
        print(f"Total references: {len(references)}")
        for sim_type in sorted(type_counts.keys()):
            print(f"  Type {sim_type}: {type_counts[sim_type]} references")
        
        print(f"\n Reference generation complete!")
        print(f" Output file: {output_file}")
    else:
        print(" No references generated!")

if __name__ == "__main__":
    main()
