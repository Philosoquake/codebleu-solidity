#!/usr/bin/env python3
"""
Basic Contract Validator using CodeBLEU

This script validates basic Solidity contracts against reference contracts
from the basic_contracts category.
"""

import os
import sys
import json
from pathlib import Path
from typing import List, Dict, Any
from datetime import datetime
import uuid

# Add the codebleu package to the path
sys.path.append(str(Path(__file__).parent.parent.parent / "codebleu-main"))

try:
    from codebleu import calc_codebleu, AVAILABLE_LANGS
except ImportError as e:
    print(f"Error importing required packages: {e}")
    print("Please ensure the codebleu-main directory is accessible")
    sys.exit(1)

class BasicContractValidator:
    """Validator for basic Solidity contracts using CodeBLEU metrics."""
    
    def __init__(self, basic_contracts_dir: str = "../dataset/basic_contracts"):
        """
        Initialize the validator.
        
        Args:
            basic_contracts_dir: Directory containing basic contract references
        """
        self.basic_contracts_dir = Path(basic_contracts_dir)
        self.reference_contracts = []
        self.results_dir = Path("../results")
        self.results_dir.mkdir(exist_ok=True)
        
    def load_reference_contracts(self) -> List[str]:
        """Load all basic contract references."""
        reference_contents = []
        
        if not self.basic_contracts_dir.exists():
            print(f"Basic contracts directory not found: {self.basic_contracts_dir}")
            return reference_contents
            
        for file_path in self.basic_contracts_dir.glob("*.sol"):
            try:
                with open(file_path, 'r', encoding='utf-8') as f:
                    content = f.read().strip()
                    if content:
                        reference_contents.append(content)
                        print(f"Loaded reference: {file_path.name} ({len(content)} chars)")
            except Exception as e:
                print(f"Error loading {file_path}: {e}")
        
        print(f"Loaded {len(reference_contents)} reference contracts")
        return reference_contents
    
    def load_test_contract(self) -> str:
        """Load the test contract from file."""
        test_file_path = Path("../validation_dataset") / "test_basic_contract.sol"
        
        if not test_file_path.exists():
            print(f"Test contract not found: {test_file_path}")
            print("Please create test_basic_contract.sol in the validation_dataset directory")
            return ""
        
        try:
            with open(test_file_path, 'r', encoding='utf-8') as f:
                content = f.read().strip()
                print(f"Loaded test contract: {test_file_path} ({len(content)} chars)")
                return content
        except Exception as e:
            print(f"Error loading test contract: {e}")
            return ""
    
    def validate_contract(self, test_content: str, reference_contents: List[str]) -> Dict[str, Any]:
        """
        Validate a contract against each basic contract reference individually.
        
        Args:
            test_content: The test contract code
            reference_contents: List of reference contract codes
            
        Returns:
            Dictionary with individual validation results for each reference
        """
        individual_results = {}
        
        for i, reference_content in enumerate(reference_contents):
            try:
                print(f"  Comparing against reference contract {i+1}...")
                
                # Compare test contract against this single reference
                result = calc_codebleu(
                    references=[[reference_content]],  # Single reference contract
                    predictions=[test_content],        # Test code
                    lang="solidity",                   # Using Solidity
                    weights=(0.25, 0.25, 0.25, 0.25)  # Equal weights for all metrics
                )
                
                # Extract all aspect scores
                codebleu_score = result.get("codebleu", 0)
                ngram_match = result.get("ngram_match_score", 0)
                weighted_ngram = result.get("weighted_ngram_match_score", 0)
                syntax_match = result.get("syntax_match_score", 0)
                dataflow_match = result.get("dataflow_match_score", 0)
                
                individual_results[f"reference_{i}"] = {
                    "codebleu_score": codebleu_score,
                    "ngram_match": ngram_match,
                    "weighted_ngram": weighted_ngram,
                    "syntax_match": syntax_match,
                    "dataflow_match": dataflow_match,
                    "validation_status": self._interpret_score(codebleu_score),
                    "all_aspects": {
                        "total_codebleu": codebleu_score,
                        "bleu_ngram": ngram_match,
                        "weighted_ngram": weighted_ngram,
                        "syntax_match": syntax_match,
                        "dataflow_match": dataflow_match
                    }
                }
                
            except Exception as e:
                print(f"Error in CodeBLEU validation against reference {i}: {e}")
                individual_results[f"reference_{i}"] = self._basic_validation(test_content, [reference_content])
        
        return individual_results
    
    def _interpret_score(self, score: float) -> str:
        """Interpret the CodeBLEU score."""
        if score >= 0.8:
            return "EXCELLENT - Matches basic contract patterns very well"
        elif score >= 0.6:
            return "GOOD - Follows basic contract patterns well"
        elif score >= 0.4:
            return "FAIR - Some basic patterns followed"
        else:
            return "POOR - Doesn't follow basic contract patterns"
    
    def _basic_validation(self, test_content: str, reference_contents: List[str]) -> Dict[str, Any]:
        """Basic validation when CodeBLEU fails."""
        # Simple pattern matching
        patterns = {
            "has_pragma": "pragma solidity" in test_content.lower(),
            "has_contract": "contract" in test_content,
            "has_function": "function" in test_content,
            "has_modifier": "modifier" in test_content,
            "has_event": "event" in test_content,
            "has_require": "require" in test_content,
            "has_constructor": "constructor" in test_content
        }
        
        pattern_score = sum(patterns.values()) / len(patterns)
        
        return {
            "basic_pattern_score": pattern_score,
            "patterns_found": patterns,
            "validation_status": self._interpret_score(pattern_score),
            "note": "Using basic pattern validation (CodeBLEU not available)"
        }
    
    def cross_validate_basic_contracts(self) -> Dict[str, Any]:
        """Cross-validate basic contracts against each other."""
        print("Cross-validating basic contracts...")
        
        reference_contents = self.load_reference_contracts()
        if len(reference_contents) < 2:
            print("Need at least 2 reference contracts for cross-validation")
            return {}
        
        results = {}
        
        # Compare each contract against others
        for i, contract1 in enumerate(reference_contents):
            other_contracts = [c for j, c in enumerate(reference_contents) if j != i]
            
            try:
                result = calc_codebleu(
                    references=[other_contracts],
                    predictions=[contract1],
                    lang="solidity",
                    weights=(0.25, 0.25, 0.25, 0.25)
                )
                
                # Extract all aspect scores
                codebleu_score = result.get("codebleu", 0)
                ngram_match = result.get("ngram_match_score", 0)
                weighted_ngram = result.get("weighted_ngram_match_score", 0)
                syntax_match = result.get("syntax_match_score", 0)
                dataflow_match = result.get("dataflow_match_score", 0)
                
                results[f"contract_{i}"] = {
                    "codebleu_score": codebleu_score,
                    "ngram_match": ngram_match,
                    "weighted_ngram": weighted_ngram,
                    "syntax_match": syntax_match,
                    "dataflow_match": dataflow_match,
                    "compared_against": len(other_contracts),
                    "status": self._interpret_score(codebleu_score),
                    "all_aspects": {
                        "total_codebleu": codebleu_score,
                        "bleu_ngram": ngram_match,
                        "weighted_ngram": weighted_ngram,
                        "syntax_match": syntax_match,
                        "dataflow_match": dataflow_match
                    }
                }
                
            except Exception as e:
                print(f"Error comparing contract {i}: {e}")
        
        return results
    
    def run_validation(self) -> Dict[str, Any]:
        """Run the complete validation process."""
        print("Basic Contract CodeBLEU Validation")
        print("=" * 50)
        
        # Load reference contracts
        reference_contents = self.load_reference_contracts()
        
        if not reference_contents:
            print("No reference contracts found!")
            return {}
        
        # Load test contract
        test_contract = self.load_test_contract()
        
        if not test_contract:
            print("No test contract found!")
            return {}
        
        # Validate test contract against each reference individually
        print("\nValidating test contract against each reference contract...")
        validation_results = self.validate_contract(test_contract, reference_contents)
        
        # Save separate result files for each reference
        saved_files = []
        for ref_key, ref_result in validation_results.items():
            ref_num = ref_key.split("_")[1]
            
            # Create individual result structure
            individual_result = {
                "test_contract_validation": ref_result,
                "reference_number": ref_num,
                "reference_count": 1
            }
            
            # Save individual result file
            filename = self.save_result(
                individual_result, 
                f"basic_contract_ref_{ref_num}",
                test_file_content=test_contract,
                reference_files={f"reference_contract_{ref_num}.sol": reference_contents[int(ref_num)]}
            )
            saved_files.append(filename)
            print(f"  Saved result for reference {ref_num}: {filename}")
        
        # Cross-validate basic contracts
        print("\nCross-validating basic contracts...")
        cross_validation = self.cross_validate_basic_contracts()
        
        # Create summary result with all individual results
        summary_results = {
            "individual_validations": validation_results,
            "cross_validation": cross_validation,
            "reference_count": len(reference_contents),
            "saved_files": saved_files
        }
        
        return summary_results
    
    def save_result(self, result_data: Dict[str, Any], validation_type: str = "basic_contract", 
                   test_file_content: str = "", reference_files: Dict[str, str] = None) -> str:
        """Save a validation result with timestamp and unique ID."""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        unique_id = str(uuid.uuid4())[:8]
        filename = f"{validation_type}_{timestamp}_{unique_id}.json"
        
        # Add metadata
        result_data["metadata"] = {
            "timestamp": datetime.now().isoformat(),
            "validation_type": validation_type,
            "result_id": unique_id,
            "filename": filename
        }
        
        # Add file contents for comparison
        result_data["files"] = {
            "test_contract": test_file_content,
            "reference_contracts": reference_files or {}
        }
        
        file_path = self.results_dir / filename
        
        with open(file_path, 'w', encoding='utf-8') as f:
            json.dump(result_data, f, indent=2, ensure_ascii=False)
        
        print(f"Result saved: {filename}")
        return filename

def main():
    """Main function to run the validation."""
    validator = BasicContractValidator()
    
    try:
        results = validator.run_validation()
        
        if results:
            # Print summary
            print("\n" + "=" * 50)
            print("VALIDATION SUMMARY")
            print("=" * 50)
            
            individual_validations = results.get("individual_validations", {})
            
            # Display individual reference comparisons
            print("Individual Reference Comparisons:")
            for ref_key, ref_result in individual_validations.items():
                ref_num = ref_key.split("_")[1]
                score = ref_result.get('codebleu_score', ref_result.get('basic_pattern_score', 0))
                status = ref_result.get('validation_status', 'Unknown')
                print(f"  Reference {ref_num}: {score:.4f} - {status}")
            
            # Show saved files
            saved_files = results.get("saved_files", [])
            if saved_files:
                print(f"\nSaved Result Files:")
                for filename in saved_files:
                    print(f"  📄 {filename}")
            
            cross_validation = results.get("cross_validation", {})
            if cross_validation:
                print(f"\nCross-Validation Results:")
                for contract, result in cross_validation.items():
                    print(f"  {contract}: {result.get('codebleu_score', 0):.4f} - {result.get('status', 'Unknown')}")
            
            print("\n✅ Validation completed successfully!")
        else:
            print("\n❌ No validation results generated.")
            
    except Exception as e:
        print(f"Error during validation: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    main() 