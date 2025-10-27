#!/usr/bin/env python3
"""
Proper Reference Mapper for CodeBLEU-Solidity Evaluation

WHEN TO USE THIS SCRIPT:
  Use this when you already have candidate .sol files and need to create
  the evaluation_test_cases.json file for evaluation.

PURPOSE:
  Maps existing candidate files to their reference files from the dataset.

WORKFLOW:
  1. Reads candidate files from candidates/type1/, type2/, type3/, type4/
  2. Extracts base filename from candidate name
  3. Finds matching reference in dataset/
  4. Creates (candidate_code, reference_code) pairs
  5. Saves to test_data/evaluation_test_cases.json

MAPPING LOGIC:
  Type 1 & Type 2 (Full contracts):
    - Candidates: type1/, type2/ folders (e.g., type1_candidate_sample_247.sol)
    - References: dataset/basic_contracts/, dataset/token_contracts/ (e.g., sample_247.sol)
  
  Type 3 & Type 4 (Extracted functions):
    - Type 3 Candidates: type3/ folder (e.g., type3_contract_0105__beforeTokenTransfer.sol)
    - Type 3 References: dataset/extracted_functions_type3/ (e.g., ref_contract_0105__beforeTokenTransfer.sol)
    - Type 4 Candidates: type4/ folder (e.g., type4_sample_074_approve.sol)
    - Type 4 References: dataset/extracted_functions_type4/ (e.g., ref_sample_074_approve.sol)

USAGE:
  python proper_reference_mapper.py

OUTPUT:
  - test_data/evaluation_test_cases.json (all test case pairs for evaluation)
  - Does NOT create backups (to avoid cluttering repository)
"""

import os
import json
import re
from pathlib import Path
from datetime import datetime
from typing import List, Dict, Any

class ProperReferenceMapper:
    """Maps existing candidate files to their correct reference files."""
    
    def __init__(self):
        self.candidates_dir = Path("candidates")
        self.dataset_dir = Path("../dataset")
        
    def extract_sample_name_from_candidate(self, filename: str, type_num: int) -> str:
        """
        Extract the original sample name from a candidate filename.
        
        Examples:
          - type1_candidate_sample_247.sol -> sample_247.sol
          - type1_reference_sample_045.sol -> sample_045.sol
          - type2_candidate_contract_0103.sol -> contract_0103.sol
        """
        # Remove type prefix and either _candidate or _reference
        pattern = f"^type{type_num}_(candidate|reference)_(.+\\.sol)$"
        match = re.match(pattern, filename)
        if match:
            return match.group(2)  # Return the base filename (group 2)
        return None
    
    def extract_function_name_from_candidate(self, filename: str, type_num: int) -> str:
        """
        Extract the reference function name from a candidate filename.
        
        Examples:
          - type3_contract_0105__beforeTokenTransfer.sol -> ref_contract_0105__beforeTokenTransfer.sol
          - type4_sample_074_approve.sol -> ref_sample_074_approve.sol
        """
        # Remove type prefix, add ref_ prefix
        pattern = f"^type{type_num}_(.+\\.sol)$"
        match = re.match(pattern, filename)
        if match:
            return f"ref_{match.group(1)}"
        return None
    
    def find_reference_file(self, ref_name: str, ref_dirs: List[Path]) -> tuple:
        """Find reference file in the specified directories."""
        for ref_dir in ref_dirs:
            ref_path = ref_dir / ref_name
            if ref_path.exists():
                try:
                    with open(ref_path, 'r', encoding='utf-8') as f:
                        content = f.read()
                    return content, ref_dir.name
                except Exception as e:
                    print(f"Warning: Could not read {ref_path}: {e}")
        return None, None
    
    def map_type1_type2_pairs(self) -> List[Dict[str, Any]]:
        """Map Type 1 and Type 2 candidates to their references (full contracts)."""
        pairs = []
        test_id = 1
        
        # Reference directories for full contracts
        ref_dirs = [
            self.dataset_dir / "basic_contracts",
            self.dataset_dir / "token_contracts"
        ]
        
        for type_num in [1, 2]:
            type_dir = self.candidates_dir / f"type{type_num}"
            if not type_dir.exists():
                print(f"Warning: {type_dir} does not exist")
                continue
            
            candidate_files = sorted(type_dir.glob("*.sol"))
            print(f"\nProcessing Type {type_num}: {len(candidate_files)} candidates")
            
            matched = 0
            unmatched = 0
            
            for candidate_file in candidate_files:
                # Read candidate code
                try:
                    with open(candidate_file, 'r', encoding='utf-8') as f:
                        candidate_code = f.read()
                except Exception as e:
                    print(f"  Warning: Could not read {candidate_file}: {e}")
                    continue
                
                # Extract reference name
                ref_name = self.extract_sample_name_from_candidate(candidate_file.name, type_num)
                if not ref_name:
                    print(f"  Warning: Could not extract reference name from {candidate_file.name}")
                    unmatched += 1
                    continue
                
                # Find reference file
                ref_code, category = self.find_reference_file(ref_name, ref_dirs)
                if ref_code is None:
                    print(f"  Warning: Reference not found for {ref_name}")
                    unmatched += 1
                    continue
                
                # Create pair
                pairs.append({
                    'id': test_id,
                    'candidate_name': candidate_file.name,
                    'reference_name': ref_name,
                    'candidate_code': candidate_code,
                    'reference_code': ref_code,
                    'similarity_type': type_num,
                    'category': category,
                    'original_file': ref_name
                })
                test_id += 1
                matched += 1
            
            print(f"  Matched: {matched}, Unmatched: {unmatched}")
        
        return pairs
    
    def map_type3_type4_pairs(self) -> List[Dict[str, Any]]:
        """Map Type 3 and Type 4 candidates to their references (extracted functions)."""
        pairs = []
        test_id = 10000  # Start from different ID to distinguish
        
        for type_num in [3, 4]:
            type_dir = self.candidates_dir / f"type{type_num}"
            ref_dir = self.dataset_dir / f"extracted_functions_type{type_num}"
            
            if not type_dir.exists():
                print(f"Warning: {type_dir} does not exist")
                continue
            
            if not ref_dir.exists():
                print(f"Warning: {ref_dir} does not exist")
                continue
            
            candidate_files = sorted(type_dir.glob("*.sol"))
            print(f"\nProcessing Type {type_num}: {len(candidate_files)} candidates")
            
            matched = 0
            unmatched = 0
            
            for candidate_file in candidate_files:
                # Read candidate code
                try:
                    with open(candidate_file, 'r', encoding='utf-8') as f:
                        candidate_code = f.read()
                except Exception as e:
                    print(f"  Warning: Could not read {candidate_file}: {e}")
                    continue
                
                # Extract reference name
                ref_name = self.extract_function_name_from_candidate(candidate_file.name, type_num)
                if not ref_name:
                    print(f"  Warning: Could not extract reference name from {candidate_file.name}")
                    unmatched += 1
                    continue
                
                # Find reference file
                ref_code, category = self.find_reference_file(ref_name, [ref_dir])
                if ref_code is None:
                    print(f"  Warning: Reference not found for {ref_name}")
                    unmatched += 1
                    continue
                
                # Create pair
                pairs.append({
                    'id': test_id,
                    'candidate_name': candidate_file.name,
                    'reference_name': ref_name,
                    'candidate_code': candidate_code,
                    'reference_code': ref_code,
                    'similarity_type': type_num,
                    'category': f"extracted_functions_type{type_num}",
                    'original_file': ref_name
                })
                test_id += 1
                matched += 1
            
            print(f"  Matched: {matched}, Unmatched: {unmatched}")
        
        return pairs
    
    def generate_all_pairs(self) -> List[Dict[str, Any]]:
        """Generate all test case pairs."""
        print("=" * 60)
        print("Proper Reference Mapper - CodeBLEU Solidity")
        print("=" * 60)
        
        # Map Type 1 & 2 (full contracts)
        type1_2_pairs = self.map_type1_type2_pairs()
        
        # Map Type 3 & 4 (extracted functions)
        type3_4_pairs = self.map_type3_type4_pairs()
        
        # Combine all pairs
        all_pairs = type1_2_pairs + type3_4_pairs
        
        # Reassign IDs sequentially
        for i, pair in enumerate(all_pairs, 1):
            pair['id'] = i
        
        print(f"\n" + "=" * 60)
        print("Summary:")
        print(f"  Type 1: {sum(1 for p in all_pairs if p['similarity_type'] == 1)} pairs")
        print(f"  Type 2: {sum(1 for p in all_pairs if p['similarity_type'] == 2)} pairs")
        print(f"  Type 3: {sum(1 for p in all_pairs if p['similarity_type'] == 3)} pairs")
        print(f"  Type 4: {sum(1 for p in all_pairs if p['similarity_type'] == 4)} pairs")
        print(f"  Total: {len(all_pairs)} test case pairs")
        print("=" * 60)
        
        return all_pairs
    
    def save_pairs(self, pairs: List[Dict[str, Any]], create_backup: bool = False):
        """
        Save pairs to JSON file.
        
        Args:
            pairs: List of test case pairs
            create_backup: Whether to create backup of existing file (default: False)
        """
        output_path = Path("test_data/evaluation_test_cases.json")
        
        # Optionally backup existing file
        if create_backup and output_path.exists():
            backup_path = Path(f"test_data/evaluation_test_cases_backup_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json")
            output_path.rename(backup_path)
            print(f"\n Backed up existing file to: {backup_path}")
        
        # Ensure test_data directory exists
        output_path.parent.mkdir(exist_ok=True)
        
        # Save new pairs
        with open(output_path, 'w', encoding='utf-8') as f:
            json.dump(pairs, f, indent=2)
        
        print(f" Saved new test cases to: {output_path}")
        print(f" Total size: {output_path.stat().st_size / 1024 / 1024:.2f} MB")

def main():
    """
    Main function.
    
    Creates mapping between existing candidate files and their references.
    Use this script when you have candidate files and need to generate test_data JSON.
    """
    mapper = ProperReferenceMapper()
    pairs = mapper.generate_all_pairs()
    
    if pairs:
        # Don't create backup by default (clutters repository)
        mapper.save_pairs(pairs, create_backup=False)
        print("\n Mapping complete!")
    else:
        print("\n No pairs generated!")

if __name__ == "__main__":
    main()

