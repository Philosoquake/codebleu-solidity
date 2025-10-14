#!/usr/bin/env python3
"""
Contract Candidate Generator for CodeBLEU-Solidity Evaluation

This module generates 4 types of similarity candidates for each verified contract
in the dataset to create systematic, realistic test cases for thesis evaluation.

Terminology:
- References: Official contracts from dataset/ (DISL Hugging Face)
- Candidates: AI-generated test cases saved to candidates/

Types of Candidates Generated:
- Type 1: Exact match with comments/whitespace changes
- Type 2: Variable renaming (same structure, different variable names)
- Type 3: Structural modifications (added/removed/reordered functions)
- Type 4: Functional similarity (semantic-preserving transformations)

This creates systematic candidate pairs for evaluation against reference contracts.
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
        
        Applies significant structural changes:
        1. Reorders existing functions (40% chance)
        2. Removes some functions (30% chance, 1-2 functions)
        3. Modifies function bodies (adds/removes statements)
        4. Changes loop structures
        
        Args:
            original_content: Original contract content
            filename: Original filename
            
        Returns:
            Modified contract with substantial structural changes
        """
        lines = original_content.split('\n')
        
        # Find contract/function boundaries
        contract_start = -1
        functions = []  # List of (start, end, name) tuples
        current_function_start = -1
        
        for i, line in enumerate(lines):
            if 'contract ' in line and '{' in line and contract_start == -1:
                contract_start = i
            elif 'function ' in line:
                current_function_start = i
                # Extract function name
                match = re.search(r'function\s+(\w+)', line)
                func_name = match.group(1) if match else f"func_{i}"
            elif current_function_start != -1 and line.strip() == '}':
                # Found end of function
                functions.append((current_function_start, i, func_name if 'func_name' in locals() else f"func_{i}"))
                current_function_start = -1
        
        if contract_start == -1 or len(functions) == 0:
            return original_content  # Can't modify, return original
        
        modified_lines = lines.copy()
        
        # Strategy 1: Reorder functions (40% of cases)
        if random.random() < 0.4 and len(functions) >= 2:
            # Extract functions from original
            function_blocks = []
            for start, end, name in functions:
                function_blocks.append((lines[start:end+1], name))
            
            # Shuffle the functions
            random.shuffle(function_blocks)
            
            # Rebuild contract with shuffled functions
            new_contract = lines[:functions[0][0]]  # Everything before first function
            for func_lines, name in function_blocks:
                new_contract.extend(func_lines)
            # Find closing brace of contract
            for i in range(functions[-1][1] + 1, len(lines)):
                new_contract.append(lines[i])
            
            modified_lines = new_contract
        
        # Strategy 2: Remove 1-2 functions (30% of cases)
        elif random.random() < 0.3 and len(functions) >= 3:
            # Remove 1-2 functions randomly
            num_to_remove = min(2, random.randint(1, 2))
            functions_to_remove = random.sample(functions, num_to_remove)
            
            # Sort by start position in reverse to remove from back to front
            functions_to_remove.sort(key=lambda x: x[0], reverse=True)
            
            for start, end, name in functions_to_remove:
                # Remove the function
                del modified_lines[start:end+1]
        
        # Strategy 3: Modify function bodies (remaining cases)
        else:
            # Modify 2-3 random functions
            num_to_modify = min(len(functions), random.randint(2, 3))
            functions_to_modify = random.sample(functions, num_to_modify)
            
            for start, end, name in functions_to_modify:
                # Add statements inside the function
                func_body_start = start + 1
                while func_body_start < end and '{' not in modified_lines[func_body_start]:
                    func_body_start += 1
                func_body_start += 1  # After opening brace
                
                indent = self._get_indentation(modified_lines[start]) + "    "
                
                # Add various statement types
                additions = random.sample([
                    f"{indent}require(msg.sender != address(0), 'Invalid sender');",
                    f"{indent}uint256 tempValue = 0;",
                    f"{indent}if (msg.sender == address(0)) revert('Zero address');",
                    f"{indent}// Structural modification added",
                ], k=2)
                
                for addition in additions:
                    modified_lines.insert(func_body_start, addition)
        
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
        Generate Type 4 reference: Functional similarity through semantic-preserving transformations.
        
        Applies transformations that preserve functionality but change implementation:
        1. Transform loop styles (for → while, while → for)
        2. Change computation patterns (inline → intermediate variables)
        3. Modify operation order (preserving semantics)
        4. Change expression styles (a += b → a = a + b)
        
        Args:
            original_content: Original contract content
            filename: Original filename
            all_contracts: All contracts organized by category
            
        Returns:
            Functionally similar contract with different implementation
        """
        modified = original_content
        
        # Apply multiple semantic-preserving transformations
        modified = self._transform_for_to_while(modified)
        modified = self._transform_augmented_assignments(modified)
        modified = self._transform_inline_to_intermediate(modified)
        modified = self._transform_operation_order(modified)
        
        # If transformations didn't change much, apply variable renaming as well
        if len(modified) > 0.95 * len(original_content):
            modified = self.generate_type2_reference(modified, filename)
        
        return modified
    
    def _transform_for_to_while(self, content: str) -> str:
        """Transform for-loops to while-loops (semantic preserving)."""
        lines = content.split('\n')
        modified_lines = []
        i = 0
        
        while i < len(lines):
            line = lines[i]
            
            # Look for simple for-loop pattern: for (uint i = 0; i < n; i++)
            match = re.match(r'(\s*)for\s*\(\s*uint(?:256)?\s+(\w+)\s*=\s*(\d+)\s*;\s*(\w+)\s*<\s*([^;]+)\s*;\s*(\w+)\+\+\s*\)', line)
            
            if match:
                indent = match.group(1)
                var_name = match.group(2)
                init_val = match.group(3)
                condition_var = match.group(4)
                limit = match.group(5)
                increment_var = match.group(6)
                
                if var_name == condition_var == increment_var:
                    # Transform to while loop
                    modified_lines.append(f"{indent}uint256 {var_name} = {init_val};")
                    modified_lines.append(f"{indent}while ({var_name} < {limit}) {{")
                    
                    # Copy loop body
                    i += 1
                    brace_count = 1
                    while i < len(lines) and brace_count > 0:
                        body_line = lines[i]
                        modified_lines.append(body_line)
                        brace_count += body_line.count('{') - body_line.count('}')
                        i += 1
                    
                    # Add increment before closing brace
                    modified_lines.insert(-1, f"{indent}    {var_name}++;")
                    i -= 1  # Back up one since we'll increment below
                else:
                    modified_lines.append(line)
            else:
                modified_lines.append(line)
            
            i += 1
        
        return '\n'.join(modified_lines)
    
    def _transform_augmented_assignments(self, content: str) -> str:
        """Transform augmented assignments: a += b → a = a + b"""
        # Transform +=, -=, *=, /= to expanded form
        transformations = [
            (r'(\w+)\s*\+=\s*([^;]+);', r'\1 = \1 + \2;'),
            (r'(\w+)\s*-=\s*([^;]+);', r'\1 = \1 - \2;'),
            (r'(\w+)\s*\*=\s*([^;]+);', r'\1 = \1 * \2;'),
            (r'(\w+)\s*/=\s*([^;]+);', r'\1 = \1 / \2;'),
        ]
        
        modified = content
        for pattern, replacement in transformations:
            modified = re.sub(pattern, replacement, modified)
        
        return modified
    
    def _transform_inline_to_intermediate(self, content: str) -> str:
        """Transform inline computations to use intermediate variables."""
        lines = content.split('\n')
        modified_lines = []
        
        for line in lines:
            # Look for return with binary expression: return a + b;
            match = re.match(r'(\s*)return\s+(\w+)\s*([+\-*/])\s*(\w+)\s*;', line)
            
            if match and random.random() < 0.3:  # 30% chance to transform
                indent = match.group(1)
                left = match.group(2)
                op = match.group(3)
                right = match.group(4)
                
                # Create intermediate variable
                modified_lines.append(f"{indent}uint256 result = {left} {op} {right};")
                modified_lines.append(f"{indent}return result;")
            else:
                modified_lines.append(line)
        
        return '\n'.join(modified_lines)
    
    def _transform_operation_order(self, content: str) -> str:
        """Transform commutative operations to different order."""
        # For expressions like a + b, sometimes use b + a
        # Only for truly commutative operations
        
        # Transform addition (commutative)
        content = re.sub(
            r'(\w+)\s*\+\s*(\w+)(?=\s*[;)])',
            lambda m: f"{m.group(2)} + {m.group(1)}" if random.random() < 0.3 else m.group(0),
            content
        )
        
        # Transform multiplication (commutative)
        content = re.sub(
            r'(\w+)\s*\*\s*(\w+)(?=\s*[;)])',
            lambda m: f"{m.group(2)} * {m.group(1)}" if random.random() < 0.3 else m.group(0),
            content
        )
        
        return content
    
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
        
        # Create candidates directory if saving files
        if save_files:
            candidates_dir = Path("candidates")
            candidates_dir.mkdir(exist_ok=True)
            print(f" Saving candidate files to: {candidates_dir.absolute()}")
        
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
                
                # Save candidate file if requested
                if save_files:
                    candidate_file = candidates_dir / type1_filename
                    with open(candidate_file, 'w', encoding='utf-8') as f:
                        f.write(type1_content)
                
                references.append({
                    'id': reference_id,
                    'candidate_name': type1_filename,
                    'reference_name': filename,
                    'candidate_code': type1_content,
                    'reference_code': content,
                    'similarity_type': 1,
                    'category': category,
                    'original_file': filename
                })
                reference_id += 1
                
                # Generate Type 2: Variable renaming
                type2_content = self.generate_type2_reference(content, filename)
                type2_filename = f'type2_reference_{filename}'
                
                # Save candidate file if requested
                if save_files:
                    candidate_file = candidates_dir / type2_filename
                    with open(candidate_file, 'w', encoding='utf-8') as f:
                        f.write(type2_content)
                
                references.append({
                    'id': reference_id,
                    'candidate_name': type2_filename,
                    'reference_name': filename,
                    'candidate_code': type2_content,
                    'reference_code': content,
                    'similarity_type': 2,
                    'category': category,
                    'original_file': filename
                })
                reference_id += 1
                
                # Generate Type 3: Structural modifications
                type3_content = self.generate_type3_reference(content, filename)
                type3_filename = f'type3_reference_{filename}'
                
                # Save candidate file if requested
                if save_files:
                    candidate_file = candidates_dir / type3_filename
                    with open(candidate_file, 'w', encoding='utf-8') as f:
                        f.write(type3_content)
                
                references.append({
                    'id': reference_id,
                    'candidate_name': type3_filename,
                    'reference_name': filename,
                    'candidate_code': type3_content,
                    'reference_code': content,
                    'similarity_type': 3,
                    'category': category,
                    'original_file': filename
                })
                reference_id += 1
                
                # Generate Type 4: Functional similarity (semantic-preserving transformations)
                type4_content = self.generate_type4_reference(content, filename, contracts)
                type4_filename = f'type4_reference_{filename}'
                
                # Save candidate file if requested
                if save_files:
                    candidate_file = candidates_dir / type4_filename
                    with open(candidate_file, 'w', encoding='utf-8') as f:
                        f.write(type4_content)
                
                references.append({
                    'id': reference_id,
                    'candidate_name': type4_filename,
                    'reference_name': filename,
                    'candidate_code': type4_content,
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
