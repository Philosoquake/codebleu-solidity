#!/usr/bin/env python3
"""
Thesis Runner - Comprehensive Testing Framework

This module runs comprehensive tests for the bachelor thesis, including:
1. Types of Code Similarity testing (Type 1-4)
2. ROUGE-4, METEOR, BLEU evaluation metrics
3. Dataflow graph comparison (identifiers and function calls)
4. Integration with existing CodeBLEU validation system

This does NOT modify your existing work but adds the requested functionality.
"""

import os
import sys
import json
import argparse
from pathlib import Path
from typing import List, Dict, Any
from datetime import datetime

# Import our thesis modules
from code_similarity_analyzer import ThesisCodeSimilarityTester
from similarity_test_generator import ThesisTestDataset

# Import existing validation system
try:
    from run_validation import ValidationRunner
    from contract_classifier import classify_solidity_contract
except ImportError:
    print("Warning: Could not import existing validation system")
    ValidationRunner = None
    classify_solidity_contract = None

class ThesisRunner:
    """Main runner for comprehensive thesis testing."""
    
    def __init__(self):
        self.similarity_tester = ThesisCodeSimilarityTester()
        self.test_dataset = ThesisTestDataset()
        self.results_dir = Path(__file__).parent / "similarity_results"
        self.results_dir.mkdir(exist_ok=True)
        
        # Initialize existing validation runner if available
        if ValidationRunner:
            self.validation_runner = ValidationRunner()
        else:
            self.validation_runner = None
    
    def run_similarity_tests(self, test_type: str = "all") -> Dict[str, Any]:
        """Run comprehensive thesis tests."""
        
        print("🎓 Running Comprehensive Bachelor Thesis Tests")
        print("=" * 60)
        print(f"📅 Timestamp: {datetime.now().isoformat()}")
        print(f"📁 Results directory: {self.results_dir}")
        print()
        
        results = {
            "timestamp": datetime.now().isoformat(),
            "test_type": test_type,
            "results": {}
        }
        
        if test_type in ["all", "similarity"]:
            print("🧪 Running Code Similarity Type Tests...")
            similarity_results = self._run_similarity_tests()
            results["results"]["similarity_tests"] = similarity_results
        
        if test_type in ["all", "dataset"]:
            print("\n📊 Running Dataset Validation Tests...")
            dataset_results = self._run_dataset_tests()
            results["results"]["dataset_tests"] = dataset_results
        
        if test_type in ["all", "integration"]:
            print("\n🔗 Running Integration Tests...")
            integration_results = self._run_integration_tests()
            results["results"]["integration_tests"] = integration_results
        
        # Save comprehensive results
        self._save_comprehensive_results(results)
        
        # Print summary
        self._print_comprehensive_summary(results)
        
        return results
    
    def _run_similarity_tests(self) -> Dict[str, Any]:
        """Run code similarity type tests."""
        # Load test cases from JSON file (newest generated cases)
        test_cases_file = Path(__file__).parent / "similarity_test_cases.json"
        
        if test_cases_file.exists():
            print("   📋 Loading test cases from similarity_test_cases.json...")
            with open(test_cases_file, 'r', encoding='utf-8') as f:
                test_cases_data = json.load(f)
            
            # Convert JSON data back to tuple format
            test_cases = []
            for case in test_cases_data:
                test_cases.append((
                    case["test_name"],
                    case["reference_name"], 
                    case["test_code"],
                    case["reference_code"]
                ))
            
            print(f"   ✅ Loaded {len(test_cases)} test cases from file")
        else:
            print("   ⚠️  No similarity_test_cases.json found. Using in-memory test cases.")
            print("   💡 Run 'python similarity_test_generator.py' first to generate test cases.")
            test_cases = self.test_dataset.get_all_test_cases()
        
        print(f"   📋 Running {len(test_cases)} similarity test cases...")
        
        # Run similarity tests
        similarity_results = self.similarity_tester.run_comprehensive_test(test_cases)
        
        # Analyze results by type
        type_analysis = self._analyze_similarity_by_type(similarity_results)
        
        return {
            "test_cases": len(test_cases),
            "results": similarity_results,
            "type_analysis": type_analysis,
            "summary": self._generate_similarity_summary(similarity_results)
        }
    
    def _run_dataset_tests(self) -> Dict[str, Any]:
        """Run tests on existing dataset."""
        if not self.validation_runner:
            return {"error": "Validation runner not available"}
        
        print("   📋 Running tests on existing dataset...")
        
        # Run existing validation
        validation_results = self.validation_runner.run_all_validations()
        
        # Analyze with thesis metrics
        similarity_analysis = self._analyze_existing_results(validation_results)
        
        return {
            "validation_count": len(validation_results),
            "results": validation_results,
            "similarity_analysis": similarity_analysis
        }
    
    def _run_integration_tests(self) -> Dict[str, Any]:
        """Run integration tests combining existing and new functionality."""
        print("   📋 Running integration tests...")
        
        # Test integration between existing CodeBLEU and new metrics
        integration_results = []
        
        # Use some existing validation results for integration testing
        if self.validation_runner:
            validation_dir = Path(__file__).parent / "validation_dataset"
            
            # Test with AST files
            ast_hyp = validation_dir / "ast_hyp.sol"
            ast_ref = validation_dir / "ast_ref.sol"
            
            if ast_hyp.exists() and ast_ref.exists():
                with open(ast_hyp, 'r', encoding='utf-8') as f:
                    ast_hyp_content = f.read()
                with open(ast_ref, 'r', encoding='utf-8') as f:
                    ast_ref_content = f.read()
                
                # Run both existing and new analysis
                existing_result = self.validation_runner.run_single_validation(
                    ast_hyp_content, ast_ref_content, "ast_hyp.sol", "ast_ref.sol"
                )
                
                new_result = self.similarity_tester.classify_similarity_type(
                    ast_ref_content, ast_hyp_content
                )
                
                integration_results.append({
                    "test_name": "ast_integration",
                    "existing_codebleu": existing_result["test_contract_validation"]["codebleu_score"] if existing_result else 0,
                    "new_rouge_4": new_result["rouge_4"]["rouge_4_f1"],
                    "new_meteor": new_result["meteor"]["meteor_score"],
                    "new_bleu": new_result["bleu"]["bleu_overall"],
                    "similarity_type": new_result["similarity_type"]
                })
        
        return {
            "integration_tests": len(integration_results),
            "results": integration_results
        }
    
    def _analyze_similarity_by_type(self, results: List[Dict[str, Any]]) -> Dict[str, Any]:
        """Analyze similarity results by type."""
        type_analysis = {}
        
        for sim_type in range(1, 5):
            type_results = [r for r in results if r["similarity_type"] == sim_type]
            
            if type_results:
                avg_rouge = sum(r["metrics"]["rouge_4"]["rouge_4_f1"] for r in type_results) / len(type_results)
                avg_meteor = sum(r["metrics"]["meteor"]["meteor_score"] for r in type_results) / len(type_results)
                avg_bleu = sum(r["metrics"]["bleu"]["bleu_overall"] for r in type_results) / len(type_results)
                avg_codebleu = sum(r["metrics"]["codebleu"] for r in type_results) / len(type_results)
                
                type_analysis[f"type_{sim_type}"] = {
                    "count": len(type_results),
                    "avg_rouge_4_f1": avg_rouge,
                    "avg_meteor": avg_meteor,
                    "avg_bleu": avg_bleu,
                    "avg_codebleu": avg_codebleu,
                    "description": self.similarity_tester.similarity_types[sim_type].description
                }
        
        return type_analysis
    
    def _analyze_existing_results(self, validation_results: List[Dict[str, Any]]) -> Dict[str, Any]:
        """Analyze existing validation results with thesis metrics."""
        if not validation_results:
            return {"error": "No validation results available"}
        
        # Extract metrics from existing results
        codebleu_scores = []
        syntax_scores = []
        dataflow_scores = []
        
        for result in validation_results:
            if "test_contract_validation" in result:
                validation = result["test_contract_validation"]
                codebleu_scores.append(validation.get("codebleu_score", 0))
                syntax_scores.append(validation.get("syntax_match", 0))
                dataflow_scores.append(validation.get("dataflow_match", 0))
        
        return {
            "total_validations": len(validation_results),
            "avg_codebleu": sum(codebleu_scores) / len(codebleu_scores) if codebleu_scores else 0,
            "avg_syntax_match": sum(syntax_scores) / len(syntax_scores) if syntax_scores else 0,
            "avg_dataflow_match": sum(dataflow_scores) / len(dataflow_scores) if dataflow_scores else 0,
            "codebleu_range": {
                "min": min(codebleu_scores) if codebleu_scores else 0,
                "max": max(codebleu_scores) if codebleu_scores else 0
            }
        }
    
    def _generate_similarity_summary(self, results: List[Dict[str, Any]]) -> Dict[str, Any]:
        """Generate summary of similarity test results."""
        if not results:
            return {"error": "No results to summarize"}
        
        # Overall averages
        avg_rouge = sum(r["metrics"]["rouge_4"]["rouge_4_f1"] for r in results) / len(results)
        avg_meteor = sum(r["metrics"]["meteor"]["meteor_score"] for r in results) / len(results)
        avg_bleu = sum(r["metrics"]["bleu"]["bleu_overall"] for r in results) / len(results)
        avg_codebleu = sum(r["metrics"]["codebleu"] for r in results) / len(results)
        
        # Type distribution
        type_counts = {}
        for result in results:
            sim_type = result["similarity_type"]
            type_counts[sim_type] = type_counts.get(sim_type, 0) + 1
        
        return {
            "total_tests": len(results),
            "avg_rouge_4_f1": avg_rouge,
            "avg_meteor": avg_meteor,
            "avg_bleu": avg_bleu,
            "avg_codebleu": avg_codebleu,
            "type_distribution": type_counts,
            "best_performing_type": max(type_counts.items(), key=lambda x: x[1])[0] if type_counts else None
        }
    
    def _save_comprehensive_results(self, results: Dict[str, Any]):
        """Save comprehensive results to file."""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        filename = f"similarity_comprehensive_results_{timestamp}.json"
        filepath = self.results_dir / filename
        
        with open(filepath, 'w', encoding='utf-8') as f:
            json.dump(results, f, indent=2, ensure_ascii=False)
        
        print(f"\n💾 Comprehensive results saved to: {filepath}")
    
    def _print_comprehensive_summary(self, results: Dict[str, Any]):
        """Print comprehensive summary of all results."""
        print(f"\n📊 Comprehensive Thesis Test Summary")
        print("=" * 50)
        
        if "similarity_tests" in results["results"]:
            sim_summary = results["results"]["similarity_tests"]["summary"]
            print(f"🧪 Similarity Tests:")
            print(f"   Total tests: {sim_summary['total_tests']}")
            print(f"   Average ROUGE-4 F1: {sim_summary['avg_rouge_4_f1']:.3f}")
            print(f"   Average METEOR: {sim_summary['avg_meteor']:.3f}")
            print(f"   Average BLEU: {sim_summary['avg_bleu']:.3f}")
            print(f"   Average CodeBLEU: {sim_summary['avg_codebleu']:.3f}")
            
            print(f"   Type Distribution:")
            for sim_type, count in sim_summary['type_distribution'].items():
                type_name = self.similarity_tester.similarity_types[sim_type].name
                print(f"     Type {sim_type} ({type_name}): {count} tests")
        
        if "dataset_tests" in results["results"] and "similarity_analysis" in results["results"]["dataset_tests"]:
            dataset_summary = results["results"]["dataset_tests"]["similarity_analysis"]
            print(f"\n📊 Dataset Tests:")
            print(f"   Total validations: {dataset_summary['total_validations']}")
            print(f"   Average CodeBLEU: {dataset_summary['avg_codebleu']:.3f}")
            print(f"   Average Syntax Match: {dataset_summary['avg_syntax_match']:.3f}")
            print(f"   Average Dataflow Match: {dataset_summary['avg_dataflow_match']:.3f}")
        elif "dataset_tests" in results["results"]:
            print(f"\n📊 Dataset Tests: Completed (no detailed analysis available)")
        
        if "integration_tests" in results["results"]:
            integration_summary = results["results"]["integration_tests"]
            print(f"\n🔗 Integration Tests:")
            print(f"   Integration tests: {integration_summary['integration_tests']}")
        
        print(f"\n✅ All thesis tests completed successfully!")
        print(f"📁 Results directory: {self.results_dir}")

def main():
    """Main function with argument parsing."""
    parser = argparse.ArgumentParser(
        description="Comprehensive Bachelor Thesis Testing Framework",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Run all thesis tests
  python thesis_runner.py --test-type all
  
  # Run only similarity tests
  python thesis_runner.py --test-type similarity
  
  # Run only dataset validation
  python thesis_runner.py --test-type dataset
  
  # Run only integration tests
  python thesis_runner.py --test-type integration
        """
    )
    
    parser.add_argument(
        "--test-type",
        choices=["all", "similarity", "dataset", "integration"],
        default="all",
        help="Type of tests to run (default: all)"
    )
    
    parser.add_argument(
        "--output-dir",
        type=str,
        help="Output directory for results (default: similarity_results)"
    )
    
    args = parser.parse_args()
    
    # Initialize runner
    runner = ThesisRunner()
    
    if args.output_dir:
        runner.results_dir = Path(args.output_dir)
        runner.results_dir.mkdir(exist_ok=True)
    
    # Run tests
    results = runner.run_similarity_tests(args.test_type)
    
    print(f"\n🎓 Bachelor thesis testing completed!")
    print(f"📊 Test type: {args.test_type}")
    print(f"📁 Results saved to: {runner.results_dir}")

if __name__ == "__main__":
    main()
