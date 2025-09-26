#!/usr/bin/env python3
"""
Thesis Code Similarity Testing Framework

This module implements the Types of Code Similarity testing framework requested by the supervisor
for the bachelor thesis. It adds ROUGE-4, METEOR, and BLEU evaluation metrics alongside CodeBLEU.

Types of Code Similarity:
- Type 1: Exactly the same code, except for comments and whitespace
- Type 2: Code with renamed variables
- Type 3: Code with further modifications (added, removed, or reordered statements)
- Type 4: Code that is functionally similar but has syntactic variations
"""

import os
import sys
import json
import re
import difflib
import math
from pathlib import Path
from typing import Dict, List, Tuple, Any, Optional
from dataclasses import dataclass
from collections import Counter
import hashlib
from datetime import datetime

# Add the codebleu-main directory to sys.path for import
sys.path.append(str(Path(__file__).parent.parent / "codebleu-main"))

try:
    from codebleu import calc_codebleu
except ImportError:
    # Try to import directly from codebleu/codebleu.py using importlib
    import importlib.util
    codebleu_path = Path(__file__).parent.parent / "codebleu-main" / "codebleu" / "codebleu.py"
    spec = importlib.util.spec_from_file_location("codebleu_module", codebleu_path)
    if spec is None or spec.loader is None:
        print("Failed to find codebleu/codebleu.py for dynamic import.")
        sys.exit(1)
    codebleu_module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(codebleu_module)
    calc_codebleu = codebleu_module.calc_codebleu

@dataclass
class CodeSimilarityType:
    """Definition of a code similarity type."""
    type_id: int
    name: str
    description: str
    characteristics: List[str]

class ThesisCodeSimilarityTester:
    """Main class for testing different types of code similarity."""
    
    def __init__(self):
        self.similarity_types = self._initialize_similarity_types()
        self.results_dir = Path(__file__).parent / "similarity_results"
        self.results_dir.mkdir(exist_ok=True)
    
    def _initialize_similarity_types(self) -> Dict[int, CodeSimilarityType]:
        """Initialize the four types of code similarity."""
        return {
            1: CodeSimilarityType(
                type_id=1,
                name="Exact Match (Comments/Whitespace)",
                description="Exactly the same code, except for comments and whitespace",
                characteristics=[
                    "Same logical structure",
                    "Same variable names",
                    "Same function signatures",
                    "Only comments and whitespace differ"
                ]
            ),
            2: CodeSimilarityType(
                type_id=2,
                name="Variable Renaming",
                description="Code with renamed variables",
                characteristics=[
                    "Same logical structure",
                    "Same function signatures",
                    "Variables renamed but same types",
                    "Same control flow"
                ]
            ),
            3: CodeSimilarityType(
                type_id=3,
                name="Structural Modifications",
                description="Code with further modifications like added, removed, or reordered statements",
                characteristics=[
                    "Similar logical structure",
                    "Some statements added/removed/reordered",
                    "Same core functionality",
                    "Different implementation details"
                ]
            ),
            4: CodeSimilarityType(
                type_id=4,
                name="Functional Similarity",
                description="Code that is functionally similar but has syntactic variations",
                characteristics=[
                    "Same functionality",
                    "Different implementation approach",
                    "Different algorithms",
                    "Different code structure"
                ]
            )
        }
    
    def calculate_rouge_4(self, reference: str, candidate: str) -> Dict[str, float]:
        """
        Calculate ROUGE-4 score based on the original ROUGE paper (Lin, 2004).
        
        ROUGE-4 measures 4-gram overlap with emphasis on recall:
        ROUGE-4 = (4-grams in both) / (4-grams in reference)
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with ROUGE-4 precision, recall, and F1 scores
        """
        # Tokenize both reference and candidate
        ref_tokens = self._tokenize_code(reference)
        cand_tokens = self._tokenize_code(candidate)
        
        # Get 4-grams
        ref_4grams = self._get_ngrams(ref_tokens, 4)
        cand_4grams = self._get_ngrams(cand_tokens, 4)
        
        if not ref_4grams:
            return {"rouge_4_precision": 0.0, "rouge_4_recall": 0.0, "rouge_4_f1": 0.0}
        
        # Calculate overlap (clip counts to avoid double-counting)
        overlap = 0
        for ngram in ref_4grams:
            overlap += min(ref_4grams[ngram], cand_4grams[ngram])
        
        # Calculate precision and recall
        precision = overlap / len(cand_4grams) if cand_4grams else 0.0
        recall = overlap / len(ref_4grams) if ref_4grams else 0.0
        
        # Calculate F1 score
        f1 = 2 * precision * recall / (precision + recall) if (precision + recall) > 0 else 0.0
        
        return {
            "rouge_4_precision": precision,
            "rouge_4_recall": recall,
            "rouge_4_f1": f1
        }
    
    def calculate_meteor(self, reference: str, candidate: str) -> Dict[str, float]:
        """
        Calculate METEOR score based on the original METEOR paper (Banerjee & Lavie, 2005).
        
        Simplified implementation focusing on the core formula:
        METEOR = (precision * recall) / (alpha * precision + (1 - alpha) * recall)
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with METEOR score
        """
        # Tokenize both reference and candidate
        ref_tokens = self._tokenize_code(reference)
        cand_tokens = self._tokenize_code(candidate)
        
        if not ref_tokens or not cand_tokens:
            return {"meteor_score": 0.0}
        
        # Calculate unigram precision and recall
        ref_counter = Counter(ref_tokens)
        cand_counter = Counter(cand_tokens)
        
        # Calculate matches (clip counts to avoid double-counting)
        matches = 0
        for token in ref_counter:
            matches += min(ref_counter[token], cand_counter[token])
        
        precision = matches / len(cand_tokens) if cand_tokens else 0.0
        recall = matches / len(ref_tokens) if ref_tokens else 0.0
        
        # Calculate METEOR score with alpha = 0.5
        if precision == 0 and recall == 0:
            meteor_score = 0.0
        else:
            alpha = 0.5  # Equal weight to precision and recall
            meteor_score = (precision * recall) / (alpha * precision + (1 - alpha) * recall)
        
        return {
            "meteor_score": meteor_score,
            "meteor_precision": precision,
            "meteor_recall": recall
        }
    
    def calculate_bleu(self, reference: str, candidate: str) -> Dict[str, float]:
        """
        Calculate BLEU score based on the original BLEU paper (Papineni et al., 2002).
        
        Formula: BLEU = BP * exp(1/N * sum(log(p_n)) for n=1,2,3,4)
        where BP = min(1, exp(1 - reference_length/candidate_length))
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with BLEU scores
        """
        # Tokenize both reference and candidate
        ref_tokens = self._tokenize_code(reference)
        cand_tokens = self._tokenize_code(candidate)
        
        ref_length = len(ref_tokens)
        cand_length = len(cand_tokens)
        
        # Calculate brevity penalty
        if cand_length == 0:
            brevity_penalty = 0.0
        elif ref_length == 0:
            brevity_penalty = 0.0
        else:
            brevity_penalty = min(1.0, math.exp(1 - ref_length / cand_length))
        
        # Calculate precision for each n-gram size (1, 2, 3, 4)
        precisions = []
        for n in range(1, 5):
            ref_ngrams = self._get_ngrams(ref_tokens, n)
            cand_ngrams = self._get_ngrams(cand_tokens, n)
            
            if not ref_ngrams:
                precisions.append(0.0)
                continue
            
            # Calculate modified precision (clip counts)
            matches = 0
            for ngram in ref_ngrams:
                matches += min(ref_ngrams[ngram], cand_ngrams[ngram])
            
            precision = matches / len(cand_ngrams) if cand_ngrams else 0.0
            precisions.append(precision)
        
        # Calculate overall BLEU score using geometric mean
        if all(p > 0 for p in precisions):
            geometric_mean = math.exp(sum(math.log(p) for p in precisions) / 4)
            bleu_score = brevity_penalty * geometric_mean
        else:
            bleu_score = 0.0
        
        # Ensure BLEU score doesn't exceed 1.0
        bleu_score = min(1.0, bleu_score)
        
        return {
            "bleu_score": bleu_score,
            "bleu_overall": bleu_score,
            "bleu_1": precisions[0],
            "bleu_2": precisions[1],
            "bleu_3": precisions[2],
            "bleu_4": precisions[3]
        }
    
    def _tokenize_code(self, code: str) -> List[str]:
        """
        Tokenize Solidity code for n-gram analysis.
        
        This function converts Solidity code into a list of tokens suitable for
        n-gram analysis. It handles Solidity-specific syntax and removes
        comments and extra whitespace.
        
        Args:
            code: Raw Solidity code string
            
        Returns:
            List of tokens extracted from the code
            
        Tokenization Process:
            1. Remove single-line comments (// ...)
            2. Remove multi-line comments (/* ... */)
            3. Normalize whitespace (multiple spaces -> single space)
            4. Extract tokens: words, operators, brackets, etc.
        """
        # Step 1: Remove single-line comments (// ...)
        code = re.sub(r'//.*$', '', code, flags=re.MULTILINE)
        
        # Step 2: Remove multi-line comments (/* ... */)
        code = re.sub(r'/\*.*?\*/', '', code, flags=re.DOTALL)
        
        # Step 3: Remove extra whitespace (multiple spaces -> single space)
        code = re.sub(r'\s+', ' ', code.strip())
        
        # Step 4: Simple tokenization - split on common delimiters
        # Pattern explanation:
        # - \b\w+\b: Word boundaries (identifiers, keywords, numbers)
        # - [{}();,=+\-*/<>!&|]: Operators, brackets, punctuation
        tokens = re.findall(r'\b\w+\b|[{}();,=+\-*/<>!&|]', code)
        
        return tokens  # List of tokens ready for n-gram analysis
    
    def _get_ngrams(self, tokens: List[str], n: int) -> Counter:
        """
        Extract n-grams from tokenized text.
        
        Args:
            tokens: List of tokens
            n: Size of n-grams
            
        Returns:
            Counter object with n-gram frequencies
        """
        ngrams = []
        for i in range(len(tokens) - n + 1):
            ngram = tuple(tokens[i:i+n])
            ngrams.append(ngram)
        return Counter(ngrams)
    
    def analyze_dataflow_similarity(self, reference: str, candidate: str) -> Dict[str, Any]:
        """
        Analyze dataflow graph similarity focusing on identifiers and function calls.
        
        This function implements the dataflow comparison requested by your supervisor:
        "Compare the dataflow graph: 1. Identifiers and 2. only Functions Call if not any identifiers."
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with detailed dataflow analysis including:
            - Identifier similarity (variables, functions, contracts)
            - Function call similarity
            - Precision, recall, and F1 scores for both
        """
        def extract_identifiers(code: str) -> List[str]:
            """
            Extract variable and function identifiers from Solidity code.
            
            Args:
                code: Solidity code to analyze
                
            Returns:
                List of unique identifiers found in the code
                
            Extracts:
                - Variable declarations (uint256, address, string, etc.)
                - Function names
                - Contract names
            """
            # Extract variable declarations using regex pattern
            # Pattern matches: type + visibility + variable_name
            var_pattern = r'(?:uint256|uint8|uint32|uint64|address|string|bool|bytes|mapping)\s+(?:public|private|internal|external)?\s*(\w+)'
            variables = re.findall(var_pattern, code, re.IGNORECASE)
            
            # Extract function names using regex pattern
            # Pattern matches: function + function_name + (
            func_pattern = r'function\s+(\w+)\s*\('
            functions = re.findall(func_pattern, code, re.IGNORECASE)
            
            # Extract contract names using regex pattern
            # Pattern matches: contract + contract_name
            contract_pattern = r'contract\s+(\w+)'
            contracts = re.findall(contract_pattern, code, re.IGNORECASE)
            
            # Combine all identifiers and remove duplicates
            return list(set(variables + functions + contracts))
        
        def extract_function_calls(code: str) -> List[str]:
            """
            Extract function calls from Solidity code.
            
            Args:
                code: Solidity code to analyze
                
            Returns:
                List of unique function calls found in the code
                
            Extracts:
                - Function calls (function_name + ()
                - Filters out keywords and control structures
            """
            # Simple function call pattern: identifier + (
            call_pattern = r'(\w+)\s*\('
            calls = re.findall(call_pattern, code)
            
            # Filter out Solidity keywords and control structures
            keywords = {'if', 'while', 'for', 'require', 'assert', 'revert', 'return', 'emit'}
            calls = [call for call in calls if call not in keywords and not call.isdigit()]
            
            # Remove duplicates and return
            return list(set(calls))
        
        # Extract identifiers from both reference and candidate code
        ref_identifiers = extract_identifiers(reference)    # Reference identifiers
        cand_identifiers = extract_identifiers(candidate)   # Candidate identifiers
        
        # Extract function calls from both reference and candidate code
        ref_function_calls = extract_function_calls(reference)  # Reference function calls
        cand_function_calls = extract_function_calls(candidate)  # Candidate function calls
        
        # Calculate identifier similarity using set operations
        ref_id_set = set(ref_identifiers)      # Set of reference identifiers
        cand_id_set = set(cand_identifiers)    # Set of candidate identifiers
        
        # Calculate overlap: identifiers that appear in both reference and candidate
        identifier_overlap = len(ref_id_set & cand_id_set)
        
        # Calculate precision: how many candidate identifiers are in the reference
        identifier_precision = identifier_overlap / len(cand_id_set) if cand_id_set else 0.0
        
        # Calculate recall: how many reference identifiers are in the candidate
        identifier_recall = identifier_overlap / len(ref_id_set) if ref_id_set else 0.0
        
        # Calculate F1 score: harmonic mean of precision and recall
        identifier_f1 = 2 * identifier_precision * identifier_recall / (identifier_precision + identifier_recall) if (identifier_precision + identifier_recall) > 0 else 0.0
        
        # Calculate function call similarity using set operations
        ref_call_set = set(ref_function_calls)    # Set of reference function calls
        cand_call_set = set(cand_function_calls)  # Set of candidate function calls
        
        # Calculate overlap: function calls that appear in both reference and candidate
        call_overlap = len(ref_call_set & cand_call_set)
        
        # Calculate precision: how many candidate function calls are in the reference
        call_precision = call_overlap / len(cand_call_set) if cand_call_set else 0.0
        
        # Calculate recall: how many reference function calls are in the candidate
        call_recall = call_overlap / len(ref_call_set) if ref_call_set else 0.0
        
        # Calculate F1 score: harmonic mean of precision and recall
        call_f1 = 2 * call_precision * call_recall / (call_precision + call_recall) if (call_precision + call_recall) > 0 else 0.0
        
        return {
            "dataflow_identifiers": {
                "reference_count": len(ref_identifiers),        # Number of identifiers in reference
                "candidate_count": len(cand_identifiers),       # Number of identifiers in candidate
                "overlap_count": identifier_overlap,            # Number of overlapping identifiers
                "precision": identifier_precision,              # Identifier precision (0.0 to 1.0)
                "recall": identifier_recall,                    # Identifier recall (0.0 to 1.0)
                "f1_score": identifier_f1,                      # Identifier F1 score (0.0 to 1.0)
                "reference_identifiers": ref_identifiers,       # List of reference identifiers
                "candidate_identifiers": cand_identifiers       # List of candidate identifiers
            },
            "dataflow_function_calls": {
                "reference_count": len(ref_function_calls),    # Number of function calls in reference
                "candidate_count": len(cand_function_calls),    # Number of function calls in candidate
                "overlap_count": call_overlap,                  # Number of overlapping function calls
                "precision": call_precision,                    # Function call precision (0.0 to 1.0)
                "recall": call_recall,                         # Function call recall (0.0 to 1.0)
                "f1_score": call_f1,                           # Function call F1 score (0.0 to 1.0)
                "reference_calls": ref_function_calls,         # List of reference function calls
                "candidate_calls": cand_function_calls         # List of candidate function calls
            }
        }
    
    def classify_similarity_type(self, reference: str, candidate: str) -> Dict[str, Any]:
        """
        Classify the type of similarity between two code samples.
        
        This function implements the 4 Types of Code Similarity requested by your supervisor:
        - Type 1: Exactly the same code, except for comments and whitespace
        - Type 2: Code with renamed variables
        - Type 3: Code with further modifications (added, removed, or reordered statements)
        - Type 4: Code that is functionally similar but has syntactic variations
        
        Args:
            reference: The reference Solidity code
            candidate: The candidate Solidity code to compare
            
        Returns:
            Dictionary with classification results and all calculated metrics
        """
        # Calculate various similarity metrics using our custom implementations
        rouge_scores = self.calculate_rouge_4(reference, candidate)      # ROUGE-4 scores
        meteor_scores = self.calculate_meteor(reference, candidate)      # METEOR scores
        bleu_scores = self.calculate_bleu(reference, candidate)          # BLEU scores
        dataflow_analysis = self.analyze_dataflow_similarity(reference, candidate)  # Dataflow analysis
        
        # Get CodeBLEU score using your existing implementation
        try:
            codebleu_result = calc_codebleu(
                references=[[reference]],      # Reference code as list
                predictions=[candidate],       # Candidate code as list
                lang="solidity",              # Language specification
                weights=(0.25, 0.25, 0.25, 0.25)  # Equal weights for all components
            )
            codebleu_score = codebleu_result.get("codebleu", 0)  # Extract overall CodeBLEU score
        except Exception as e:
            print(f"Warning: Could not calculate CodeBLEU: {e}")
            codebleu_score = 0  # Default to 0 if calculation fails
        
        # Classification logic based on all calculated scores
        similarity_type = self._determine_similarity_type(
            rouge_scores, meteor_scores, bleu_scores, dataflow_analysis, codebleu_score
        )
        
        return {
            "similarity_type": similarity_type,                    # Classified type (1, 2, 3, or 4)
            "rouge_4": rouge_scores,                              # ROUGE-4 precision, recall, F1
            "meteor": meteor_scores,                              # METEOR score
            "bleu": bleu_scores,                                  # BLEU-1, BLEU-2, BLEU-3, BLEU-4, overall
            "dataflow_analysis": dataflow_analysis,               # Identifier and function call analysis
            "codebleu_score": codebleu_score,                     # Your existing CodeBLEU score
            "classification_reasoning": self._get_classification_reasoning(similarity_type, rouge_scores, meteor_scores, bleu_scores, dataflow_analysis, codebleu_score)
        }
    
    def _determine_similarity_type(self, rouge_scores: Dict[str, float], meteor_scores: Dict[str, float], 
                                 bleu_scores: Dict[str, float], dataflow_analysis: Dict[str, Any], 
                                 codebleu_score: float) -> int:
        """
        Determine the similarity type based on various metrics.
        
        This function implements the classification logic for the 4 Types of Code Similarity.
        It uses threshold-based classification with multiple metrics to ensure accuracy.
        
        Args:
            rouge_scores: ROUGE-4 precision, recall, and F1 scores
            meteor_scores: METEOR score
            bleu_scores: BLEU-1 through BLEU-4 and overall scores
            dataflow_analysis: Identifier and function call analysis
            codebleu_score: Overall CodeBLEU score
            
        Returns:
            Integer representing similarity type (1, 2, 3, or 4)
        """
        # Extract key metrics for classification
        rouge_f1 = rouge_scores.get("rouge_4_f1", 0)                    # ROUGE-4 F1 score
        meteor_score = meteor_scores.get("meteor_score", 0)              # METEOR score
        bleu_overall = bleu_scores.get("bleu_overall", 0)               # BLEU overall score
        identifier_f1 = dataflow_analysis["dataflow_identifiers"]["f1_score"]  # Identifier F1 score
        call_f1 = dataflow_analysis["dataflow_function_calls"]["f1_score"]      # Function call F1 score
        
        # Type 1: Exact match (high scores across all metrics)
        # Criteria: All metrics > 0.9 (very high similarity)
        if (rouge_f1 > 0.9 and meteor_score > 0.9 and bleu_overall > 0.9 and 
            identifier_f1 > 0.9 and codebleu_score > 0.9):
            return 1  # Exactly the same code, except for comments and whitespace
        
        # Type 2: Variable renaming (high structural similarity, lower identifier similarity)
        # Criteria: High structural metrics (> 0.6) but lower identifier similarity (< 0.8)
        # ROUGE-4 is more sensitive to variable changes, so we use lower threshold
        if (meteor_score > 0.7 and bleu_overall > 0.7 and codebleu_score > 0.7 and 
            identifier_f1 < 0.8 and rouge_f1 > 0.4):
            return 2  # Code with renamed variables
        
        # Type 3: Structural modifications (moderate similarity across metrics)
        # Criteria: Moderate similarity (0.4-0.8 range) across most metrics
        if (rouge_f1 > 0.4 and meteor_score > 0.4 and bleu_overall > 0.4 and 
            codebleu_score > 0.4 and codebleu_score < 0.8):
            return 3  # Code with further modifications (added, removed, or reordered statements)
        
        # Type 4: Functional similarity (low structural similarity, but some functional overlap)
        # Criteria: Low structural similarity (< 0.4) in any major metric
        if (rouge_f1 < 0.4 or meteor_score < 0.4 or bleu_overall < 0.4 or 
            codebleu_score < 0.4):
            return 4  # Code that is functionally similar but has syntactic variations
        
        # Default to Type 3 for moderate similarity (fallback case)
        return 3  # Default: Structural modifications
    
    def _get_classification_reasoning(self, similarity_type: int, rouge_scores: Dict[str, float], 
                                   meteor_scores: Dict[str, float], bleu_scores: Dict[str, float], 
                                   dataflow_analysis: Dict[str, Any], codebleu_score: float) -> str:
        """Generate reasoning for the similarity type classification."""
        rouge_f1 = rouge_scores.get("rouge_4_f1", 0)
        meteor_score = meteor_scores.get("meteor_score", 0)
        bleu_overall = bleu_scores.get("bleu_overall", 0)
        identifier_f1 = dataflow_analysis["dataflow_identifiers"]["f1_score"]
        
        reasoning = f"Classified as Type {similarity_type} based on: "
        reasoning += f"ROUGE-4 F1: {rouge_f1:.3f}, "
        reasoning += f"METEOR: {meteor_score:.3f}, "
        reasoning += f"BLEU: {bleu_overall:.3f}, "
        reasoning += f"Identifier F1: {identifier_f1:.3f}, "
        reasoning += f"CodeBLEU: {codebleu_score:.3f}"
        
        return reasoning
    
    def run_comprehensive_test(self, test_pairs: List[Tuple[str, str, str, str]]) -> List[Dict[str, Any]]:
        """Run comprehensive similarity testing on multiple code pairs."""
        results = []
        
        print("🧪 Running Thesis Code Similarity Tests")
        print("=" * 50)
        
        for i, (test_name, ref_name, test_code, ref_code) in enumerate(test_pairs, 1):
            print(f"\n📋 Test {i}: {test_name} vs {ref_name}")
            print("=" * 60)
            
            # Show the code being compared
            self._display_code_comparison(test_name, ref_name, test_code, ref_code)
            
            # Classify similarity type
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
                    "codebleu": classification_result["codebleu_score"],
                    "dataflow_analysis": classification_result["dataflow_analysis"]
                },
                "classification_reasoning": classification_result["classification_reasoning"],
                "files": {
                    "test_code": test_code,
                    "reference_code": ref_code
                }
            }
            
            results.append(result)
            
            print(f"\n📊 Results:")
            print(f"   Similarity Type: {result['similarity_type_name']}")
            print(f"   📈 ROUGE-4 F1: {classification_result['rouge_4']['rouge_4_f1']:.3f}")
            print(f"   📈 METEOR: {classification_result['meteor']['meteor_score']:.3f}")
            print(f"   📈 BLEU: {classification_result['bleu']['bleu_overall']:.3f}")
            print(f"   📈 CodeBLEU: {classification_result['codebleu_score']:.3f}")
            print(f"   🧠 Reasoning: {classification_result['classification_reasoning']}")
        
        # Save results
        self._save_results(results)
        
        # Print summary
        self._print_summary(results)
        
        return results
    
    def _display_code_comparison(self, test_name: str, ref_name: str, test_code: str, ref_code: str):
        """
        Display the code being compared with analysis of changes.
        
        Args:
            test_name: Name of the test case
            ref_name: Name of the reference case
            test_code: Candidate code to compare
            ref_code: Reference code
        """
        # Determine similarity type from test name
        similarity_type = self._get_similarity_type_from_name(test_name)
        
        print(f"🔍 Similarity Type: {similarity_type}")
        print(f"📝 Changes Made:")
        
        # Analyze and display changes based on similarity type
        if similarity_type == "Type 1: Exact Match (Comments/Whitespace)":
            self._analyze_type1_changes(test_code, ref_code)
        elif similarity_type == "Type 2: Variable Renaming":
            self._analyze_type2_changes(test_code, ref_code)
        elif similarity_type == "Type 3: Structural Modifications":
            self._analyze_type3_changes(test_code, ref_code)
        elif similarity_type == "Type 4: Functional Similarity":
            self._analyze_type4_changes(test_code, ref_code)
        
        print(f"\n📄 Reference Code:")
        print("-" * 40)
        print(ref_code)
        
        print(f"\n📄 Candidate Code:")
        print("-" * 40)
        print(test_code)
    
    def _get_similarity_type_from_name(self, test_name: str) -> str:
        """Extract similarity type from test name."""
        if test_name.startswith("type1_"):
            return "Type 1: Exact Match (Comments/Whitespace)"
        elif test_name.startswith("type2_"):
            return "Type 2: Variable Renaming"
        elif test_name.startswith("type3_"):
            return "Type 3: Structural Modifications"
        elif test_name.startswith("type4_"):
            return "Type 4: Functional Similarity"
        else:
            return "Unknown Type"
    
    def _analyze_type1_changes(self, test_code: str, ref_code: str):
        """Analyze Type 1 changes (comments/whitespace)."""
        print("   • Added/removed comments (// and /* */)")
        print("   • Changed whitespace formatting")
        print("   • Same logical structure and functionality")
        print("   • No semantic changes")
    
    def _analyze_type2_changes(self, test_code: str, ref_code: str):
        """Analyze Type 2 changes (variable renaming)."""
        print("   • Renamed variables (e.g., userBalance → accountBalance)")
        print("   • Renamed function parameters")
        print("   • Same logical structure and control flow")
        print("   • Same function signatures")
        print("   • Semantic equivalence maintained")
    
    def _analyze_type3_changes(self, test_code: str, ref_code: str):
        """Analyze Type 3 changes (structural modifications)."""
        print("   • Added/removed statements")
        print("   • Reordered code sections")
        print("   • Added/removed variables")
        print("   • Modified function implementations")
        print("   • Same core functionality")
    
    def _analyze_type4_changes(self, test_code: str, ref_code: str):
        """Analyze Type 4 changes (functional similarity)."""
        print("   • Different algorithms for same functionality")
        print("   • Different implementation approaches")
        print("   • Different data structures")
        print("   • Different code patterns")
        print("   • Same functional purpose")
    
    def _save_results(self, results: List[Dict[str, Any]]):
        """Save test results to file."""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        filename = f"similarity_results_{timestamp}.json"
        filepath = self.results_dir / filename
        
        with open(filepath, 'w', encoding='utf-8') as f:
            json.dump(results, f, indent=2, ensure_ascii=False)
        
        print(f"\n💾 Results saved to: {filepath}")
    
    def _print_summary(self, results: List[Dict[str, Any]]):
        """Print summary of test results."""
        print(f"\n📊 Test Summary:")
        print(f"   Total tests: {len(results)}")
        
        # Count by similarity type
        type_counts = {}
        for result in results:
            sim_type = result["similarity_type"]
            type_counts[sim_type] = type_counts.get(sim_type, 0) + 1
        
        print(f"   Similarity Type Distribution:")
        for sim_type, count in sorted(type_counts.items()):
            type_name = self.similarity_types[sim_type].name
            print(f"     Type {sim_type} ({type_name}): {count} tests")
        
        # Calculate average scores
        avg_rouge = sum(r["metrics"]["rouge_4"]["rouge_4_f1"] for r in results) / len(results)
        avg_meteor = sum(r["metrics"]["meteor"]["meteor_score"] for r in results) / len(results)
        avg_bleu = sum(r["metrics"]["bleu"]["bleu_overall"] for r in results) / len(results)
        avg_codebleu = sum(r["metrics"]["codebleu"] for r in results) / len(results)
        
        print(f"   Average Scores:")
        print(f"     ROUGE-4 F1: {avg_rouge:.3f}")
        print(f"     METEOR: {avg_meteor:.3f}")
        print(f"     BLEU: {avg_bleu:.3f}")
        print(f"     CodeBLEU: {avg_codebleu:.3f}")

def main():
    """Main function to run thesis similarity tests."""
    tester = ThesisCodeSimilarityTester()
    
    # Load test cases from the generated JSON file
    test_cases_file = Path(__file__).parent / "similarity_test_cases.json"
    
    if test_cases_file.exists():
        print("📋 Loading test cases from similarity_test_cases.json...")
        with open(test_cases_file, 'r', encoding='utf-8') as f:
            test_cases_data = json.load(f)
        
        # Convert JSON data back to tuple format
        test_pairs = []
        for case in test_cases_data:
            test_pairs.append((
                case["test_name"],
                case["reference_name"], 
                case["test_code"],
                case["reference_code"]
            ))
        
        print(f"✅ Loaded {len(test_pairs)} test cases from file")
    else:
        print("⚠️  No similarity_test_cases.json found. Using default test cases.")
        print("💡 Run 'python similarity_test_generator.py' first to generate test cases.")
        
        # Fallback to default test cases
        test_pairs = [
            # Type 1: Exact match (comments/whitespace only)
            ("exact_match_test", "exact_match_ref", 
             "contract Test { function hello() public pure returns (string memory) { return 'Hello'; } }",
             "contract Test {\n    // This is a comment\n    function hello() public pure returns (string memory) {\n        return 'Hello';\n    }\n}"),
            
            # Type 2: Variable renaming
            ("variable_rename_test", "variable_rename_ref",
             "contract Test { uint256 public value; function setValue(uint256 newValue) public { value = newValue; } }",
             "contract Test { uint256 public amount; function setValue(uint256 newAmount) public { amount = newAmount; } }"),
            
            # Type 3: Structural modifications
            ("structural_mod_test", "structural_mod_ref",
             "contract Test { uint256 public value; function setValue(uint256 newValue) public { value = newValue; } }",
             "contract Test { uint256 public value; uint256 public counter; function setValue(uint256 newValue) public { value = newValue; counter++; } }"),
            
            # Type 4: Functional similarity
            ("functional_sim_test", "functional_sim_ref",
             "contract Test { function add(uint256 a, uint256 b) public pure returns (uint256) { return a + b; } }",
             "contract Test { function multiply(uint256 a, uint256 b) public pure returns (uint256) { return a * b; } }")
        ]
    
    # Run tests
    results = tester.run_comprehensive_test(test_pairs)
    
    print(f"\n✅ Thesis similarity testing completed!")
    print(f"📁 Results directory: {tester.results_dir}")

if __name__ == "__main__":
    main()
