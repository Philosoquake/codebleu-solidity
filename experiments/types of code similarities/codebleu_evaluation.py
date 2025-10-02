#!/usr/bin/env python3
"""
CodeBLEU Evaluation Script - Solidity Extension
==============================================

This script runs the complete CodeBLEU evaluation with:
- Warning suppression for clean output
- Proper field mapping (reference_code, test_code)
- All 4 metrics working correctly
- Balanced sample size (300 tests per type)
- Comprehensive evaluation results

Author: CodeBLEU-Solidity Extension
Date: October 1, 2025
"""

import sys
import json
import os
import warnings
from pathlib import Path
from datetime import datetime
from typing import Dict, List, Any

# Suppress all warnings for clean output
warnings.filterwarnings("ignore")
import logging
logging.getLogger().setLevel(logging.ERROR)

# Add the current directory to Python path
sys.path.append(str(Path(__file__).parent))

from official_metrics import OfficialMetricsTester

def load_latest_references():
    """Load the latest contract references file."""
    # First check test_data directory
    test_data_dir = Path("test_data")
    reference_files = list(test_data_dir.glob("evaluation_test_cases.json"))
    
    # If not found, check current directory
    if not reference_files:
        references_dir = Path(".")
        reference_files = list(references_dir.glob("evaluation_test_cases.json"))
    if not reference_files:
        print(" No reference files found!")
        return []
    
    # Prefer corrected references if they exist
    corrected_files = [f for f in reference_files if "corrected" in f.name]
    if corrected_files:
        latest_file = max(corrected_files, key=lambda x: x.stat().st_mtime)
    else:
        latest_file = max(reference_files, key=lambda x: x.stat().st_mtime)
    print(f" Loading references from: {latest_file}")
    
    with open(latest_file, 'r') as f:
        references = json.load(f)
    
    print(f" Loaded {len(references)} test cases")
    return references

def get_balanced_sample(references: List[Dict], sample_per_type: int = 300) -> List[Dict]:
    """Get a balanced sample with equal representation from each similarity type."""
    type_counts = {1: 0, 2: 0, 3: 0, 4: 0}
    sample = []
    
    for reference in references:
        similarity_type = reference.get("similarity_type", 1)
        if type_counts[similarity_type] < sample_per_type:
            sample.append(reference)
            type_counts[similarity_type] += 1
            
            # Check if we have enough samples
            if all(count >= sample_per_type for count in type_counts.values()):
                break
    
    print(f" Balanced sample: {len(sample)} tests")
    for t in range(1, 5):
        count = type_counts[t]
        print(f"   Type {t}: {count} tests")
    
    return sample

def run_codebleu_evaluation():
    """Run the CodeBLEU evaluation with balanced sampling."""
    print(" CODEBLEU EVALUATION - Solidity Extension")
    print("=" * 60)
    
    # Load references
    references = load_latest_references()
    if not references:
        return
    
    # Get balanced sample (300 per type = 1200 total)
    test_cases = get_balanced_sample(references, sample_per_type=300)
    
    # Initialize tester
    tester = OfficialMetricsTester()
    
    results = []
    type_counts = {1: 0, 2: 0, 3: 0, 4: 0}
    type_scores = {1: {"codebleu": [], "rouge_4": [], "meteor": [], "bleu": []},
                  2: {"codebleu": [], "rouge_4": [], "meteor": [], "bleu": []},
                  3: {"codebleu": [], "rouge_4": [], "meteor": [], "bleu": []},
                  4: {"codebleu": [], "rouge_4": [], "meteor": [], "bleu": []}}
    
    print(f"\n Processing {len(test_cases)} test cases...")
    print("-" * 60)
    
    for i, test_case in enumerate(test_cases):
        try:
            # Extract test information
            test_id = test_case.get("id", i + 1)
            similarity_type = test_case.get("similarity_type", 1)
            reference_code = test_case.get("reference_code", "")
            candidate_code = test_case.get("test_code", "")
            test_name = test_case.get("test_name", f"test_{test_id}")
            reference_name = test_case.get("reference_name", f"reference_{test_id}")
            
            if not reference_code or not candidate_code:
                print(f"  Test {i+1}: Empty code - skipping")
                continue
            
            # Calculate metrics
            codebleu_score = tester.calculate_codebleu(reference_code, candidate_code)
            rouge_scores = tester.calculate_rouge_4_official(reference_code, candidate_code)
            meteor_scores = tester.calculate_meteor_official(reference_code, candidate_code)
            bleu_scores = tester.calculate_bleu_official(reference_code, candidate_code)
            
            # Store scores
            type_scores[similarity_type]["codebleu"].append(codebleu_score)
            type_scores[similarity_type]["rouge_4"].append(rouge_scores.get("rouge_4_f1", 0.0))
            type_scores[similarity_type]["meteor"].append(meteor_scores.get("meteor_score", 0.0))
            type_scores[similarity_type]["bleu"].append(bleu_scores.get("bleu_score", 0.0))
            type_counts[similarity_type] += 1
            
            # Create detailed result
            result = {
                "test_id": test_id,
                "test_name": test_name,
                "reference_name": reference_name,
                "similarity_type": similarity_type,
                "similarity_type_name": f"Type {similarity_type}",
                "timestamp": datetime.now().isoformat(),
                "reference_code_preview": reference_code[:200] + "..." if len(reference_code) > 200 else reference_code,
                "candidate_code_preview": candidate_code[:200] + "..." if len(candidate_code) > 200 else candidate_code,
                "code_length_analysis": {
                    "reference_length": len(reference_code),
                    "candidate_length": len(candidate_code),
                    "length_difference": abs(len(reference_code) - len(candidate_code))
                },
                "metrics": {
                    "codebleu": codebleu_score,
                    "rouge_4_precision": rouge_scores.get("rouge_4_precision", 0.0),
                    "rouge_4_recall": rouge_scores.get("rouge_4_recall", 0.0),
                    "rouge_4_f1": rouge_scores.get("rouge_4_f1", 0.0),
                    "meteor": meteor_scores.get("meteor_score", 0.0),
                    "bleu": bleu_scores.get("bleu_score", 0.0)
                }
            }
            
            results.append(result)
            
            # Progress update
            if (i + 1) % 100 == 0:
                print(f" Processed {i+1}/{len(test_cases)} tests...")
                
        except Exception as e:
            print(f" Test {i+1} failed: {e}")
            continue
    
    print(f"\n Completed processing {len(results)} tests")
    print("=" * 60)
    
    # Calculate and display results
    print(" CODEBLEU EVALUATION RESULTS")
    print("=" * 60)
    
    total_scores = {"codebleu": [], "rouge_4": [], "meteor": [], "bleu": []}
    
    for t in range(1, 5):
        type_name = ["", "Exact Match (Comments/Whitespace)", "Variable Renaming", 
                    "Structural Modifications", "Functional Similarity"][t]
        
        count = type_counts[t]
        if count == 0:
            continue
            
        # Calculate averages
        avg_codebleu = sum(type_scores[t]["codebleu"]) / count
        avg_rouge = sum(type_scores[t]["rouge_4"]) / count
        avg_meteor = sum(type_scores[t]["meteor"]) / count
        avg_bleu = sum(type_scores[t]["bleu"]) / count
        
        # Add to total
        total_scores["codebleu"].extend(type_scores[t]["codebleu"])
        total_scores["rouge_4"].extend(type_scores[t]["rouge_4"])
        total_scores["meteor"].extend(type_scores[t]["meteor"])
        total_scores["bleu"].extend(type_scores[t]["bleu"])
        
        print(f"\nType {t}: {type_name}")
        print(f"   Test Count: {count} tests")
        print(f"   Average Scores:")
        print(f"     - CodeBLEU: {avg_codebleu:.3f}")
        print(f"     - ROUGE-4:  {avg_rouge:.3f}")
        print(f"     - METEOR:   {avg_meteor:.3f}")
        print(f"     - BLEU:     {avg_bleu:.3f}")
    
    # Overall averages
    total_count = sum(type_counts.values())
    overall_codebleu = sum(total_scores["codebleu"]) / total_count
    overall_rouge = sum(total_scores["rouge_4"]) / total_count
    overall_meteor = sum(total_scores["meteor"]) / total_count
    overall_bleu = sum(total_scores["bleu"]) / total_count
    
    print(f"\n OVERALL AVERAGE SCORES:")
    print(f"   - CodeBLEU: {overall_codebleu:.3f}")
    print(f"   - ROUGE-4:  {overall_rouge:.3f}")
    print(f"   - METEOR:   {overall_meteor:.3f}")
    print(f"   - BLEU:     {overall_bleu:.3f}")
    
    # Save detailed results
    results_dir = Path("evaluation_results")
    results_dir.mkdir(exist_ok=True)
    
    output_file = results_dir / f"codebleu_evaluation_results_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
    with open(output_file, 'w') as f:
        json.dump({
            "analysis_metadata": {
                "timestamp": datetime.now().isoformat(),
                "total_tests": total_count,
                "analysis_type": "CodeBLEU Evaluation"
            },
            "type_distribution": {
                f"Type {t}": {
                    "count": type_counts[t],
                    "description": ["", "Exact Match (Comments/Whitespace)", "Variable Renaming", 
                                  "Structural Modifications", "Functional Similarity"][t],
                    "average_scores": {
                        "codebleu": sum(type_scores[t]["codebleu"]) / max(type_counts[t], 1),
                        "rouge_4_f1": sum(type_scores[t]["rouge_4"]) / max(type_counts[t], 1),
                        "meteor": sum(type_scores[t]["meteor"]) / max(type_counts[t], 1),
                        "bleu": sum(type_scores[t]["bleu"]) / max(type_counts[t], 1)
                    }
                } for t in range(1, 5) if type_counts[t] > 0
            },
            "overall_statistics": {
                "total_tests": total_count,
                "average_scores": {
                    "codebleu": overall_codebleu,
                    "rouge_4_f1": overall_rouge,
                    "meteor": overall_meteor,
                    "bleu": overall_bleu
                }
            },
            "detailed_results": results
        }, f, indent=2)
    
    print(f"\n Detailed results saved to: {output_file}")
    print("\n CodeBLEU evaluation completed!")
    
    return {
        "codebleu": overall_codebleu,
        "rouge_4": overall_rouge,
        "meteor": overall_meteor,
        "bleu": overall_bleu,
        "total_tests": total_count
    }

if __name__ == "__main__":
    run_codebleu_evaluation()
