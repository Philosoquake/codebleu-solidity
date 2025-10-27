#!/usr/bin/env python3
"""
CodeBLEU Evaluation Script - Solidity Extension
==============================================

This script runs the complete CodeBLEU evaluation with:
- Warning suppression for clean output
- Proper field mapping (reference_code from dataset/, candidate_code from candidates/)
- All 4 metrics working correctly
- Balanced sample size (300 tests per type)
- Comprehensive evaluation results

Terminology:
- References: Official contracts from dataset/ (DISL Hugging Face)
- Candidates: AI-generated test cases from candidates/

Author: CodeBLEU-Solidity Extension
Date: October 2025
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
    """Get a sample with specified max per type (or all available if less)."""
    type_counts = {1: 0, 2: 0, 3: 0, 4: 0}
    sample = []
    
    # Separate by type
    by_type = {1: [], 2: [], 3: [], 4: []}
    for reference in references:
        similarity_type = reference.get("similarity_type", 1)
        by_type[similarity_type].append(reference)
    
    # Take up to sample_per_type from each (or all if fewer available)
    for t in range(1, 5):
        available = len(by_type[t])
        to_take = min(available, sample_per_type)
        sample.extend(by_type[t][:to_take])
        type_counts[t] = to_take
    
    print(f" Sample: {len(sample)} tests")
    for t in range(1, 5):
        count = type_counts[t]
        available = len(by_type[t])
        if count == available:
            print(f"   Type {t}: {count} tests (all available)")
        else:
            print(f"   Type {t}: {count} tests (sampled from {available})")
    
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
    type_scores = {1: {"codebleu": [], "ngram": [], "weighted_ngram": [], "syntax": [], "dataflow": [], "rouge_4": [], "meteor": [], "bleu": []},
                  2: {"codebleu": [], "ngram": [], "weighted_ngram": [], "syntax": [], "dataflow": [], "rouge_4": [], "meteor": [], "bleu": []},
                  3: {"codebleu": [], "ngram": [], "weighted_ngram": [], "syntax": [], "dataflow": [], "rouge_4": [], "meteor": [], "bleu": []},
                  4: {"codebleu": [], "ngram": [], "weighted_ngram": [], "syntax": [], "dataflow": [], "rouge_4": [], "meteor": [], "bleu": []}}
    
    print(f"\n Processing {len(test_cases)} test cases...")
    print("-" * 60)
    
    for i, test_case in enumerate(test_cases):
        try:
            # Extract test information
            test_id = test_case.get("id", i + 1)
            similarity_type = test_case.get("similarity_type", 1)
            reference_code = test_case.get("reference_code", "")  # From dataset/ (official DISL)
            candidate_code = test_case.get("candidate_code", "")  # From candidates/ (AI-generated)
            candidate_name = test_case.get("candidate_name", f"candidate_{test_id}")
            reference_name = test_case.get("reference_name", f"reference_{test_id}")
            
            if not reference_code or not candidate_code:
                print(f"  Test {i+1}: Empty code - skipping")
                continue
            
            # Calculate metrics
            codebleu_scores = tester.calculate_codebleu(reference_code, candidate_code)
            rouge_scores = tester.calculate_rouge_4_official(reference_code, candidate_code)
            meteor_scores = tester.calculate_meteor_official(reference_code, candidate_code)
            bleu_scores = tester.calculate_bleu_official(reference_code, candidate_code)
            
            # Store scores (including CodeBLEU components)
            type_scores[similarity_type]["codebleu"].append(codebleu_scores.get("codebleu", 0.0))
            type_scores[similarity_type]["ngram"].append(codebleu_scores.get("ngram_match_score", 0.0))
            type_scores[similarity_type]["weighted_ngram"].append(codebleu_scores.get("weighted_ngram_match_score", 0.0))
            type_scores[similarity_type]["syntax"].append(codebleu_scores.get("syntax_match_score", 0.0))
            type_scores[similarity_type]["dataflow"].append(codebleu_scores.get("dataflow_match_score", 0.0))
            type_scores[similarity_type]["rouge_4"].append(rouge_scores.get("rouge_4_f1", 0.0))
            type_scores[similarity_type]["meteor"].append(meteor_scores.get("meteor_score", 0.0))
            type_scores[similarity_type]["bleu"].append(bleu_scores.get("bleu_score", 0.0))
            type_counts[similarity_type] += 1
            
            # Create detailed result
            result = {
                "test_id": test_id,
                "candidate_name": candidate_name,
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
                    "codebleu": codebleu_scores.get("codebleu", 0.0),
                    "codebleu_components": {
                        "ngram_match_score": codebleu_scores.get("ngram_match_score", 0.0),
                        "weighted_ngram_match_score": codebleu_scores.get("weighted_ngram_match_score", 0.0),
                        "syntax_match_score": codebleu_scores.get("syntax_match_score", 0.0),
                        "dataflow_match_score": codebleu_scores.get("dataflow_match_score", 0.0)
                    },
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
        avg_ngram = sum(type_scores[t]["ngram"]) / count
        avg_weighted_ngram = sum(type_scores[t]["weighted_ngram"]) / count
        avg_syntax = sum(type_scores[t]["syntax"]) / count
        avg_dataflow = sum(type_scores[t]["dataflow"]) / count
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
        print(f"         • N-gram Match: {avg_ngram:.3f}")
        print(f"         • Weighted N-gram Match: {avg_weighted_ngram:.3f}")
        print(f"         • Syntax Match: {avg_syntax:.3f}")
        print(f"         • DataFlow Match: {avg_dataflow:.3f}")
        print(f"     - ROUGE-4:  {avg_rouge:.3f}")
        print(f"     - METEOR:   {avg_meteor:.3f}")
        print(f"     - BLEU:     {avg_bleu:.3f}")
    
    # Calculate both weighted and simple averages
    total_count = sum(type_counts.values())
    
    # WEIGHTED AVERAGE: Each test has equal weight (recommended for reporting)
    # This weighs types by their test counts: Type 1 (300) and Type 2 (300) contribute more
    weighted_codebleu = sum(total_scores["codebleu"]) / total_count
    weighted_rouge = sum(total_scores["rouge_4"]) / total_count
    weighted_meteor = sum(total_scores["meteor"]) / total_count
    weighted_bleu = sum(total_scores["bleu"]) / total_count
    
    # SIMPLE AVERAGE: Each type has equal weight (1/4 each regardless of test count)
    # Treats all 4 types equally: Type 3 (45 tests) counts same as Type 1 (300 tests)
    type_avg_codebleu = []
    type_avg_rouge = []
    type_avg_meteor = []
    type_avg_bleu = []
    for t in range(1, 5):
        if type_counts[t] > 0:
            type_avg_codebleu.append(sum(type_scores[t]["codebleu"]) / type_counts[t])
            type_avg_rouge.append(sum(type_scores[t]["rouge_4"]) / type_counts[t])
            type_avg_meteor.append(sum(type_scores[t]["meteor"]) / type_counts[t])
            type_avg_bleu.append(sum(type_scores[t]["bleu"]) / type_counts[t])
    
    simple_codebleu = sum(type_avg_codebleu) / len(type_avg_codebleu) if type_avg_codebleu else 0
    simple_rouge = sum(type_avg_rouge) / len(type_avg_rouge) if type_avg_rouge else 0
    simple_meteor = sum(type_avg_meteor) / len(type_avg_meteor) if type_avg_meteor else 0
    simple_bleu = sum(type_avg_bleu) / len(type_avg_bleu) if type_avg_bleu else 0
    
    print(f"\n" + "=" * 60)
    print(" OVERALL AVERAGE SCORES")
    print("=" * 60)
    
    print(f"\n WEIGHTED AVERAGE (by test count):")
    print(f"   Calculation: Each test has equal weight")
    print(f"   Formula: (300×Type1 + 300×Type2 + 45×Type3 + 41×Type4) / {total_count}")
    print(f"   - CodeBLEU: {weighted_codebleu:.3f}")
    print(f"   - ROUGE-4:  {weighted_rouge:.3f}")
    print(f"   - METEOR:   {weighted_meteor:.3f}")
    print(f"   - BLEU:     {weighted_bleu:.3f}")
    
    print(f"\n SIMPLE AVERAGE (by type - equal weight per type):")
    print(f"   Calculation: Each type has equal weight (1/4 each)")
    print(f"   Formula: (Type1 + Type2 + Type3 + Type4) / 4")
    print(f"   - CodeBLEU: {simple_codebleu:.3f}")
    print(f"   - ROUGE-4:  {simple_rouge:.3f}")
    print(f"   - METEOR:   {simple_meteor:.3f}")
    print(f"   - BLEU:     {simple_bleu:.3f}")
    
    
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
                        "codebleu_components": {
                            "ngram_match": sum(type_scores[t]["ngram"]) / max(type_counts[t], 1),
                            "weighted_ngram_match": sum(type_scores[t]["weighted_ngram"]) / max(type_counts[t], 1),
                            "syntax_match": sum(type_scores[t]["syntax"]) / max(type_counts[t], 1),
                            "dataflow_match": sum(type_scores[t]["dataflow"]) / max(type_counts[t], 1)
                        },
                        "rouge_4_f1": sum(type_scores[t]["rouge_4"]) / max(type_counts[t], 1),
                        "meteor": sum(type_scores[t]["meteor"]) / max(type_counts[t], 1),
                        "bleu": sum(type_scores[t]["bleu"]) / max(type_counts[t], 1)
                    }
                } for t in range(1, 5) if type_counts[t] > 0
            },
            "overall_statistics": {
                "total_tests": total_count,
                "weighted_average": {
                    "description": "Each test has equal weight (recommended for reporting)",
                    "formula": f"(300×Type1 + 300×Type2 + 45×Type3 + 41×Type4) / {total_count}",
                    "codebleu": weighted_codebleu,
                    "rouge_4_f1": weighted_rouge,
                    "meteor": weighted_meteor,
                    "bleu": weighted_bleu
                },
                "simple_average": {
                    "description": "Each type has equal weight (1/4 each)",
                    "formula": "(Type1 + Type2 + Type3 + Type4) / 4",
                    "codebleu": simple_codebleu,
                    "rouge_4_f1": simple_rouge,
                    "meteor": simple_meteor,
                    "bleu": simple_bleu
                }
            },
            "detailed_results": results
        }, f, indent=2)
    
    print(f"\n Detailed results saved to: {output_file}")
    print("\n CodeBLEU evaluation completed!")
    
    return {
        "weighted_average": {
            "codebleu": weighted_codebleu,
            "rouge_4": weighted_rouge,
            "meteor": weighted_meteor,
            "bleu": weighted_bleu
        },
        "simple_average": {
            "codebleu": simple_codebleu,
            "rouge_4": simple_rouge,
            "meteor": simple_meteor,
            "bleu": simple_bleu
        },
        "total_tests": total_count
    }

def evaluate_section_3_tests():
    """
    Evaluate the predefined section_3_tests pairs.
    These are carefully crafted test cases for demonstrating CodeBLEU capabilities.
    """
    print("\n" + "=" * 60)
    print(" SECTION 3 TESTS EVALUATION")
    print("=" * 60)
    
    section_3_path = Path("../../dataset/section_3_tests")
    if not section_3_path.exists():
        section_3_path = Path("../dataset/section_3_tests")
    
    if not section_3_path.exists():
        print(" Section 3 tests directory not found!")
        return
    
    # Define test pairs
    test_pairs = [
        ("ast_ref.sol", "ast_hyp.sol", "AST Matching Test"),
        ("df_ref.sol", "df_hyp.sol", "DataFlow Test"),
        ("df_ref.sol", "df_hyp_good.sol", "DataFlow Good Match"),
        ("df_ref.sol", "df_hyp_bad.sol", "DataFlow Bad Match"),
        ("dataflow_state_ref.sol", "dataflow_state.sol", "DataFlow State Test"),
        ("dataflow_complex_ref.sol", "dataflow_complex.sol", "DataFlow Complex Test"),
        ("syntax_events_ref.sol", "syntax_events.sol", "Syntax Events Test"),
        ("syntax_inheritance_ref.sol", "syntax_inheritance.sol", "Syntax Inheritance Test"),
        ("complex_multicontract_ref.sol", "complex_multicontract.sol", "Complex Multi-Contract Test"),
        ("token_erc20_ref.sol", "token_erc20.sol", "Token ERC20 Test")
    ]
    
    tester = OfficialMetricsTester()
    results = []
    
    print(f"\n Testing {len(test_pairs)} predefined pairs...\n")
    
    for ref_file, cand_file, test_name in test_pairs:
        try:
            # Read reference and candidate
            ref_path = section_3_path / ref_file
            cand_path = section_3_path / cand_file
            
            if not ref_path.exists() or not cand_path.exists():
                print(f"    {test_name}: Files not found")
                continue
            
            with open(ref_path, 'r') as f:
                reference_code = f.read()
            with open(cand_path, 'r') as f:
                candidate_code = f.read()
            
            # Calculate metrics
            codebleu_scores = tester.calculate_codebleu(reference_code, candidate_code)
            rouge_scores = tester.calculate_rouge_4_official(reference_code, candidate_code)
            meteor_scores = tester.calculate_meteor_official(reference_code, candidate_code)
            bleu_scores = tester.calculate_bleu_official(reference_code, candidate_code)
            
            result = {
                "test_name": test_name,
                "reference_file": ref_file,
                "candidate_file": cand_file,
                "metrics": {
                    "codebleu": codebleu_scores.get("codebleu", 0.0),
                    "codebleu_components": {
                        "ngram_match_score": codebleu_scores.get("ngram_match_score", 0.0),
                        "weighted_ngram_match_score": codebleu_scores.get("weighted_ngram_match_score", 0.0),
                        "syntax_match_score": codebleu_scores.get("syntax_match_score", 0.0),
                        "dataflow_match_score": codebleu_scores.get("dataflow_match_score", 0.0)
                    },
                    "rouge_4_f1": rouge_scores.get("rouge_4_f1", 0.0),
                    "meteor": meteor_scores.get("meteor_score", 0.0),
                    "bleu": bleu_scores.get("bleu_score", 0.0)
                }
            }
            results.append(result)
            
            # Display result
            print(f" {test_name}:")
            print(f"   CodeBLEU: {codebleu_scores.get('codebleu', 0.0):.3f}")
            print(f"     • N-gram Match: {codebleu_scores.get('ngram_match_score', 0.0):.3f}")
            print(f"     • Weighted N-gram: {codebleu_scores.get('weighted_ngram_match_score', 0.0):.3f}")
            print(f"     • Syntax Match: {codebleu_scores.get('syntax_match_score', 0.0):.3f}")
            print(f"     • DataFlow Match: {codebleu_scores.get('dataflow_match_score', 0.0):.3f}")
            print(f"   ROUGE-4:  {rouge_scores.get('rouge_4_f1', 0.0):.3f}")
            print(f"   METEOR:   {meteor_scores.get('meteor_score', 0.0):.3f}")
            print(f"   BLEU:     {bleu_scores.get('bleu_score', 0.0):.3f}\n")
            
        except Exception as e:
            print(f"  ✗ {test_name} failed: {e}\n")
    
    # Calculate and display averages
    if results:
        total_tests = len(results)
        avg_codebleu = sum(r["metrics"]["codebleu"] for r in results) / total_tests
        avg_ngram = sum(r["metrics"]["codebleu_components"]["ngram_match_score"] for r in results) / total_tests
        avg_weighted_ngram = sum(r["metrics"]["codebleu_components"]["weighted_ngram_match_score"] for r in results) / total_tests
        avg_syntax = sum(r["metrics"]["codebleu_components"]["syntax_match_score"] for r in results) / total_tests
        avg_dataflow = sum(r["metrics"]["codebleu_components"]["dataflow_match_score"] for r in results) / total_tests
        avg_rouge = sum(r["metrics"]["rouge_4_f1"] for r in results) / total_tests
        avg_meteor = sum(r["metrics"]["meteor"] for r in results) / total_tests
        avg_bleu = sum(r["metrics"]["bleu"] for r in results) / total_tests
        
        print("=" * 60)
        print(f" SECTION 3 TESTS - AVERAGE SCORES ({total_tests} tests):")
        print(f"   - CodeBLEU: {avg_codebleu:.3f}")
        print(f"       • N-gram Match: {avg_ngram:.3f}")
        print(f"       • Weighted N-gram: {avg_weighted_ngram:.3f}")
        print(f"       • Syntax Match: {avg_syntax:.3f}")
        print(f"       • DataFlow Match: {avg_dataflow:.3f}")
        print(f"   - ROUGE-4:  {avg_rouge:.3f}")
        print(f"   - METEOR:   {avg_meteor:.3f}")
        print(f"   - BLEU:     {avg_bleu:.3f}")
        print("=" * 60)
        
        # Save results
        results_dir = Path("evaluation_results")
        results_dir.mkdir(exist_ok=True)
        output_file = results_dir / f"section_3_tests_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        with open(output_file, 'w') as f:
            json.dump({
                "test_results": results,
                "average_scores": {
                    "codebleu": avg_codebleu,
                    "codebleu_components": {
                        "ngram_match": avg_ngram,
                        "weighted_ngram_match": avg_weighted_ngram,
                        "syntax_match": avg_syntax,
                        "dataflow_match": avg_dataflow
                    },
                    "rouge_4_f1": avg_rouge,
                    "meteor": avg_meteor,
                    "bleu": avg_bleu,
                    "total_tests": total_tests
                }
            }, f, indent=2)
        print(f"\n Section 3 results saved to: {output_file}")
    
    return results

if __name__ == "__main__":
    # Run main evaluation
    run_codebleu_evaluation()
    
    # Run section 3 tests
    evaluate_section_3_tests()
