#!/usr/bin/env python3
"""
Official Metrics Implementation for Code Similarity Analysis

This module uses official libraries for ROUGE-4, METEOR, and BLEU metrics
to ensure standardized and reliable scores for thesis evaluation.

Features:
- ROUGE-4: Using rouge-score library (official implementation)
- METEOR: Using NLTK library (official implementation)  
- BLEU: Using sacrebleu library (standardized implementation)
- Solidity-specific preprocessing for code analysis

This replaces our custom implementations with official, peer-reviewed libraries
for more reliable and comparable results.
"""

import os
import sys
import json
import re
import math
from pathlib import Path
from typing import Dict, List, Tuple, Any, Optional
from dataclasses import dataclass
from collections import Counter
import hashlib
from datetime import datetime

# Official libraries
from rouge_score import rouge_scorer
import sacrebleu
import nltk
from nltk.translate.meteor_score import meteor_score
from nltk.tokenize import word_tokenize

# Download required NLTK data
try:
    nltk.data.find('tokenizers/punkt')
except LookupError:
    nltk.download('punkt')

try:
    nltk.data.find('corpora/wordnet')
except LookupError:
    nltk.download('wordnet')

# Add the codebleu-main directory to sys.path for import
# IMPORTANT: Use insert(0, ...) to prioritize local version over globally installed package
sys.path.insert(0, str(Path(__file__).parent.parent.parent / "codebleu-main"))

try:
    from codebleu import calc_codebleu
except ImportError:
    # Try to import directly from codebleu/codebleu.py using importlib
    import importlib.util
    codebleu_path = Path(__file__).parent.parent.parent / "codebleu-main" / "codebleu" / "codebleu.py"
    spec = importlib.util.spec_from_file_location("codebleu_module", codebleu_path)
    if spec is None or spec.loader is None:
        print("Failed to find codebleu/codebleu.py for dynamic import.")
        sys.exit(1)
    codebleu_module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(codebleu_module)
    calc_codebleu = codebleu_module.calc_codebleu

@dataclass
class SimilarityType:
    """Represents a similarity type with name and description."""
    name: str
    description: str

class OfficialMetricsTester:
    """
    Official metrics implementation using peer-reviewed libraries.
    
    This class provides standardized implementations of ROUGE-4, METEOR, and BLEU
    using official libraries to ensure reliable and comparable results for thesis evaluation.
    """
    
    def __init__(self):
        """Initialize the metrics tester with official libraries."""
        # Initialize ROUGE scorer
        self.rouge_scorer = rouge_scorer.RougeScorer(['rouge4'], use_stemmer=False)
        
        # Define similarity types
        self.similarity_types = {
            1: SimilarityType(
                name="Exact Match (Comments/Whitespace)",
                description="Exactly the same code, except for comments and whitespace"
            ),
            2: SimilarityType(
                name="Variable Renaming", 
                description="Code with renamed variables"
            ),
            3: SimilarityType(
                name="Structural Modifications",
                description="Code with further modifications (added, removed, or reordered statements)"
            ),
            4: SimilarityType(
                name="Functional Similarity",
                description="Code that is functionally similar but has syntactic variations"
            )
        }
    
    def preprocess_code(self, code: str) -> str:
        """
        Preprocess Solidity code for official metrics.
        
        This function prepares Solidity code for analysis by official libraries
        while preserving the essential structure for similarity comparison.
        
        Args:
            code: Raw Solidity code string
            
        Returns:
            Preprocessed code string suitable for official metrics
        """
        # Remove comments but preserve structure
        # Single-line comments
        code = re.sub(r'//.*$', '', code, flags=re.MULTILINE)
        # Multi-line comments
        code = re.sub(r'/\*.*?\*/', '', code, flags=re.DOTALL)
        
        # Normalize whitespace but preserve line structure
        lines = code.split('\n')
        processed_lines = []
        for line in lines:
            # Remove leading/trailing whitespace
            line = line.strip()
            if line:  # Keep non-empty lines
                processed_lines.append(line)
        
        # Join with single spaces for tokenization
        return ' '.join(processed_lines)
    
    def calculate_rouge_4_official(self, reference: str, candidate: str) -> Dict[str, float]:
        """
        Calculate ROUGE-4 using official rouge-score library.
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with ROUGE-4 precision, recall, and F1 scores
        """
        try:
            # Preprocess code for ROUGE analysis
            ref_preprocessed = self.preprocess_code(reference)
            cand_preprocessed = self.preprocess_code(candidate)
            
            # Calculate ROUGE-4 using official library
            scores = self.rouge_scorer.score(ref_preprocessed, cand_preprocessed)
            rouge_4 = scores['rouge4']
            
            # Ensure scores are capped at 1.0
            precision = min(rouge_4.precision, 1.0)
            recall = min(rouge_4.recall, 1.0)
            f1 = min(rouge_4.fmeasure, 1.0)
            
            return {
                "rouge_4_precision": precision,
                "rouge_4_recall": recall,
                "rouge_4_f1": f1
            }
        except Exception as e:
            print(f"Warning: ROUGE-4 calculation failed: {e}")
            return {"rouge_4_precision": 0.0, "rouge_4_recall": 0.0, "rouge_4_f1": 0.0}
    
    def calculate_meteor_official(self, reference: str, candidate: str) -> Dict[str, float]:
        """
        Calculate METEOR using official NLTK library.
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with METEOR score
        """
        try:
            # Preprocess code for METEOR analysis
            ref_preprocessed = self.preprocess_code(reference)
            cand_preprocessed = self.preprocess_code(candidate)
            
            # Tokenize for METEOR
            ref_tokens = word_tokenize(ref_preprocessed)
            cand_tokens = word_tokenize(cand_preprocessed)
            
            # Calculate METEOR using official NLTK implementation
            meteor_score_val = meteor_score([ref_tokens], cand_tokens)
            
            # Ensure score is capped at 1.0
            meteor_score_val = min(meteor_score_val, 1.0)
            
            return {"meteor_score": meteor_score_val}
        except Exception as e:
            print(f"Warning: METEOR calculation failed: {e}")
            return {"meteor_score": 0.0}
    
    def calculate_bleu_official(self, reference: str, candidate: str) -> Dict[str, float]:
        """
        Calculate BLEU using official sacrebleu library.
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with BLEU scores
        """
        try:
            # Preprocess code for BLEU analysis
            ref_preprocessed = self.preprocess_code(reference)
            cand_preprocessed = self.preprocess_code(candidate)
            
            # Calculate BLEU using official sacrebleu library
            # sacrebleu expects reference as list and candidate as string
            bleu_score = sacrebleu.sentence_bleu(cand_preprocessed, [ref_preprocessed])
            
            # Extract BLEU score (sacrebleu returns a BLEU object)
            bleu_value = bleu_score.score / 100.0  # Convert from 0-100 to 0-1 scale
            
            # Ensure score is capped at 1.0
            bleu_value = min(bleu_value, 1.0)
            
            return {
                "bleu_score": bleu_value,
                "bleu_overall": bleu_value
            }
        except Exception as e:
            print(f"Warning: BLEU calculation failed: {e}")
            return {"bleu_score": 0.0, "bleu_overall": 0.0}
    
    def calculate_codebleu(self, reference: str, candidate: str) -> Dict[str, float]:
        """
        Calculate CodeBLEU using your extended implementation.
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with CodeBLEU score and its components:
            - codebleu: Overall CodeBLEU score
            - ngram_match_score: Weighted n-gram match score
            - weighted_ngram_match_score: Weighted n-gram match score
            - syntax_match_score: Syntax match score
            - dataflow_match_score: Data flow graph match score
        """
        try:
            codebleu_result = calc_codebleu(
                references=[[reference]],
                predictions=[candidate],
                lang="solidity",
                weights=(0.25, 0.25, 0.25, 0.25)
            )
            return {
                "codebleu": codebleu_result.get("codebleu", 0.0),
                "ngram_match_score": codebleu_result.get("ngram_match_score", 0.0),
                "weighted_ngram_match_score": codebleu_result.get("weighted_ngram_match_score", 0.0),
                "syntax_match_score": codebleu_result.get("syntax_match_score", 0.0),
                "dataflow_match_score": codebleu_result.get("dataflow_match_score", 0.0)
            }
        except Exception as e:
            print(f"Warning: CodeBLEU calculation failed: {e}")
            return {
                "codebleu": 0.0,
                "ngram_match_score": 0.0,
                "weighted_ngram_match_score": 0.0,
                "syntax_match_score": 0.0,
                "dataflow_match_score": 0.0
            }
    
    def classify_similarity_type(self, reference: str, candidate: str) -> Dict[str, Any]:
        """
        Classify similarity type and calculate all metrics using official libraries.
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with classification results and all calculated metrics
        """
        # Calculate metrics using official libraries
        rouge_scores = self.calculate_rouge_4_official(reference, candidate)
        meteor_scores = self.calculate_meteor_official(reference, candidate)
        bleu_scores = self.calculate_bleu_official(reference, candidate)
        codebleu_scores = self.calculate_codebleu(reference, candidate)
        
        # Classify similarity type based on CodeBLEU score (most reliable)
        similarity_type = self._determine_similarity_type(
            rouge_scores, meteor_scores, bleu_scores, codebleu_scores["codebleu"]
        )
        
        return {
            "similarity_type": similarity_type,
            "rouge_4": rouge_scores,
            "meteor": meteor_scores,
            "bleu": bleu_scores,
            "codebleu_scores": codebleu_scores,
            "classification_reasoning": self._get_classification_reasoning(
                similarity_type, rouge_scores, meteor_scores, bleu_scores, codebleu_scores["codebleu"]
            )
        }
    
    def _determine_similarity_type(self, rouge_scores: Dict[str, float], 
                                 meteor_scores: Dict[str, float], 
                                 bleu_scores: Dict[str, float], 
                                 codebleu_score: float) -> int:
        """
        Determine similarity type based on CodeBLEU score (most reliable metric).
        
        Args:
            rouge_scores: ROUGE-4 precision, recall, and F1 scores
            meteor_scores: METEOR score
            bleu_scores: BLEU scores
            codebleu_score: Overall CodeBLEU score
            
        Returns:
            Integer representing similarity type (1, 2, 3, or 4)
        """
        # Use CodeBLEU as primary classifier (most reliable for code similarity)
        if codebleu_score > 0.95:
            return 1  # Exact match
        elif codebleu_score > 0.70:
            return 2  # Variable renaming (high similarity)
        elif codebleu_score > 0.40:
            return 3  # Structural modifications (moderate similarity)
        else:
            return 4  # Functional similarity (low similarity)
    
    def _get_classification_reasoning(self, similarity_type: int, 
                                   rouge_scores: Dict[str, float], 
                                   meteor_scores: Dict[str, float], 
                                   bleu_scores: Dict[str, float], 
                                   codebleu_score: float) -> str:
        """Generate reasoning for the similarity type classification."""
        rouge_f1 = rouge_scores.get("rouge_4_f1", 0)
        meteor_score = meteor_scores.get("meteor_score", 0)
        bleu_overall = bleu_scores.get("bleu_overall", 0)
        
        reasoning = f"Classified as Type {similarity_type} based on: "
        reasoning += f"CodeBLEU: {codebleu_score:.3f} (primary), "
        reasoning += f"ROUGE-4 F1: {rouge_f1:.3f}, "
        reasoning += f"METEOR: {meteor_score:.3f}, "
        reasoning += f"BLEU: {bleu_overall:.3f}"
        
        return reasoning
    
    def run_comprehensive_test(self, test_pairs: List[Tuple[str, str, str, str]], verbose: bool = False) -> List[Dict[str, Any]]:
        """Run comprehensive similarity testing using official libraries."""
        results = []
        
        print("Running Thesis Code Similarity Tests (Official Libraries)")
        print("=" * 60)
        
        total_tests = len(test_pairs)
        
        for i, (test_name, ref_name, test_code, ref_code) in enumerate(test_pairs, 1):
            # Show progress every 50 tests
            if verbose or i % 50 == 0 or i == 1 or i == total_tests:
                print(f"\n Progress: {i}/{total_tests} tests ({i/total_tests*100:.1f}%)")
            
            # Classify similarity type and calculate metrics
            classification_result = self.classify_similarity_type(ref_code, test_code)
            
            # Create comprehensive result
            result = {
                "test_id": i,
                "test_name": test_name,
                "reference_name": ref_name,
                "timestamp": datetime.now().isoformat(),
                "similarity_type": classification_result["similarity_type"],
                "similarity_type_name": self.similarity_types[classification_result["similarity_type"]].name,
                "similarity_type_description": self.similarity_types[classification_result["similarity_type"]].description,
                "metrics": {
                    "rouge_4": classification_result["rouge_4"],
                    "meteor": classification_result["meteor"],
                    "bleu": classification_result["bleu"],
                    "codebleu": classification_result["codebleu_scores"]
                },
                "classification_reasoning": classification_result["classification_reasoning"],
                "files": {
                    "test_code": test_code,
                    "reference_code": ref_code
                }
            }
            
            results.append(result)
            
            # Show key results for milestones
            if verbose or i % 100 == 0 or i == total_tests:
                print(f"   Type: {result['similarity_type_name']}")
                print(f"   CodeBLEU: {classification_result['codebleu_scores']['codebleu']:.3f}, "
                      f"ROUGE-4: {classification_result['rouge_4']['rouge_4_f1']:.3f}, "
                      f"METEOR: {classification_result['meteor']['meteor_score']:.3f}, "
                      f"BLEU: {classification_result['bleu']['bleu_overall']:.3f}")
        
        # Save results
        self._save_results(results)
        
        # Print summary
        self._print_summary(results)
        
        return results
    
    def _save_results(self, results: List[Dict[str, Any]]):
        """Save results to JSON file."""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        results_file = f"similarity_results/similarity_results_official_{timestamp}.json"
        
        # Ensure results directory exists
        os.makedirs("similarity_results", exist_ok=True)
        
        with open(results_file, 'w') as f:
            json.dump(results, f, indent=2)
        
        print(f"\n Results saved to: {results_file}")
    
    def _print_summary(self, results: List[Dict[str, Any]]):
        """Print analysis summary."""
        if not results:
            print("No results to summarize.")
            return
        
        # Calculate averages
        total_cb = sum(r['metrics']['codebleu']['codebleu'] for r in results)
        total_rouge = sum(r['metrics']['rouge_4']['rouge_4_f1'] for r in results)
        total_meteor = sum(r['metrics']['meteor']['meteor_score'] for r in results)
        total_bleu = sum(r['metrics']['bleu']['bleu_overall'] for r in results)
        count = len(results)
        
        print(f"\n Test Summary:")
        print(f"   Total tests: {count}")
        
        # Type distribution
        type_counts = {}
        for result in results:
            sim_type = result['similarity_type']
            type_counts[sim_type] = type_counts.get(sim_type, 0) + 1
        
        print(f"   Similarity Type Distribution:")
        for sim_type in sorted(type_counts.keys()):
            type_name = self.similarity_types[sim_type].name
            count_type = type_counts[sim_type]
            print(f"     {type_name}: {count_type} tests")
        
        print(f"   Average Scores:")
        print(f"     CodeBLEU: {total_cb/count:.3f}")
        print(f"     ROUGE-4 F1: {total_rouge/count:.3f}")
        print(f"     METEOR: {total_meteor/count:.3f}")
        print(f"     BLEU: {total_bleu/count:.3f}")

def main():
    """Main function for testing the official metrics implementation."""
    tester = OfficialMetricsTester()
    
    # Test with sample code
    reference = """
    pragma solidity ^0.8.0;
    
    contract Test {
        uint256 public value;
        
        function setValue(uint256 _value) public {
            value = _value;
        }
    }
    """
    
    candidate = """
    pragma solidity ^0.8.0;
    
    contract Test {
        uint256 public value;
        
        function setValue(uint256 _value) public {
            value = _value;
        }
    }
    """
    
    result = tester.classify_similarity_type(reference, candidate)
    print("Test Result:", json.dumps(result, indent=2))

if __name__ == "__main__":
    main()
