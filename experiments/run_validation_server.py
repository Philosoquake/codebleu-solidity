#!/usr/bin/env python3
"""
Run Validation Tests & Web Server

This script provides:
1. Automated validation tests using validation_dataset/ files
2. Web interface for manual contract comparison
3. Results caching and detailed reporting

Usage:
    # Start web server only (manual upload/compare)
    python run_validation_server.py --server
    
    # Run automated validations + start server
    python run_validation_server.py --server --run-validations
    
    # Run validations only (no server)
    python run_validation_server.py --run-validations

Output:
    - Results saved to results/ directory
    - Web interface at http://localhost:8000/reports/dashboard.html
    - Cached results for faster re-runs
"""

import os
import sys
import json
import argparse
import hashlib
import threading
import time
import webbrowser
from pathlib import Path
from datetime import datetime
import uuid
import difflib
import cgi
import tempfile
from http.server import HTTPServer, SimpleHTTPRequestHandler

# Import the contract classifier
try:
    from classify_contracts import classify_solidity_contract, get_contract_types
except ImportError:
    # Fallback if classifier is not available
    def classify_solidity_contract(contract_content: str) -> dict:
        return {
            "contract_type": "unknown",
            "display_name": "Unknown",
            "confidence": 0.0,
            "description": "Contract type could not be determined",
            "classification_method": "fallback"
        }
    
    def get_contract_types() -> list:
        return [
            {"value": "basic_contracts", "label": "Basic Contracts", "description": "Basic utility contracts"},
            {"value": "token_contracts", "label": "Token Contracts", "description": "ERC-20, ERC-721, ERC-1155 tokens"},
            {"value": "complex_contracts", "label": "Complex Contracts", "description": "Advanced smart contracts"},
            {"value": "advanced_contracts", "label": "Advanced Contracts", "description": "Sophisticated DeFi and governance contracts"}
        ]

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

# Import additional metrics from the similarity analysis framework
try:
    sys.path.insert(0, str(Path(__file__).parent / "types of code similarities"))
    from metrics_implementation import ThesisCodeSimilarityTester
    metrics_tester = ThesisCodeSimilarityTester()
    METRICS_AVAILABLE = True
except ImportError:
    print("Warning: Additional metrics (ROUGE-4, METEOR, BLEU) not available")
    metrics_tester = None
    METRICS_AVAILABLE = False

class ValidationRunner:
    """Main validation runner with caching and result management."""
    
    def __init__(self, results_dir: str = "results"):
        self.results_dir = Path(results_dir)
        self.results_dir.mkdir(exist_ok=True)
        self.validation_dir = Path(__file__).parent / "validation_dataset"
        self.dataset_dir = Path(__file__).parent / "dataset" / "basic_contracts"
        
    def get_test_hash(self, test_content: str, reference_content: str) -> str:
        """Generate a hash for the test pair to enable caching."""
        combined = f"{test_content.strip()}\n---\n{reference_content.strip()}"
        return hashlib.md5(combined.encode()).hexdigest()[:8]
    
    def load_cached_result(self, test_hash: str) -> dict:
        """Load cached result if it exists."""
        cache_file = self.results_dir / f"cache_{test_hash}.json"
        if cache_file.exists():
            try:
                with open(cache_file, 'r') as f:
                    return json.load(f)
            except Exception as e:
                print(f"Warning: Could not load cached result: {e}")
        return None
    
    def save_cached_result(self, test_hash: str, result: dict):
        """Save result to cache."""
        cache_file = self.results_dir / f"cache_{test_hash}.json"
        try:
            with open(cache_file, 'w') as f:
                json.dump(result, f, indent=2)
        except Exception as e:
            print(f"Warning: Could not save cached result: {e}")
    
    def compare_results(self, old_result: dict, new_result: dict) -> bool:
        """Compare if two results are identical (for caching)."""
        if not old_result or not new_result:
            return False
        
        # Compare key metrics
        old_metrics = old_result.get("test_contract_validation", {})
        new_metrics = new_result.get("test_contract_validation", {})
        
        metrics_to_compare = ["codebleu_score", "dataflow_match", "syntax_match", "ngram_match", "weighted_ngram"]
        
        for metric in metrics_to_compare:
            if abs(old_metrics.get(metric, 0) - new_metrics.get(metric, 0)) > 0.001:
                return False
        
        return True
    
    def interpret_score(self, score: float) -> str:
        """Interpret the CodeBLEU score."""
        if score >= 0.8:
            return "EXCELLENT - Matches patterns very well"
        elif score >= 0.6:
            return "GOOD - Follows patterns well"
        elif score >= 0.4:
            return "FAIR - Some patterns followed"
        else:
            return "POOR - Doesn't follow patterns"
    
    def get_unified_diff(self, ref_code: str, hyp_code: str, ref_name: str = "Reference", hyp_name: str = "Hypothesis") -> str:
        """Generate unified diff between reference and hypothesis."""
        ref_lines = ref_code.splitlines(keepends=True)
        hyp_lines = hyp_code.splitlines(keepends=True)
        diff = difflib.unified_diff(ref_lines, hyp_lines, fromfile=ref_name, tofile=hyp_name)
        return ''.join(diff)
    
    def explain_score(self, codebleu_score: float, ngram: float, weighted_ngram: float, syntax: float, dataflow: float) -> str:
        """Generate explanation for the score."""
        reasons = []
        if codebleu_score >= 0.8:
            reasons.append("Excellent overall match.")
        elif codebleu_score >= 0.6:
            reasons.append("Good match, but some differences exist.")
        elif codebleu_score >= 0.4:
            reasons.append("Partial match; some structure or logic differs.")
        else:
            reasons.append("Poor match; contracts are structurally or semantically different.")
        
        if syntax < 0.5:
            reasons.append("Low syntax (AST) match: code structure differs.")
        if dataflow < 0.5:
            reasons.append("Low dataflow match: variable dependencies differ.")
        if ngram < 0.5:
            reasons.append("Low n-gram match: token overlap is low.")
        if weighted_ngram < 0.5:
            reasons.append("Low weighted n-gram match: keyword/token overlap is low.")
        
        return ' '.join(reasons)
    
    def run_single_validation(self, test_content: str, reference_content: str, test_name: str, reference_name: str) -> dict:
        """Run a single validation with caching."""
        
        # Generate test hash for caching
        test_hash = self.get_test_hash(test_content, reference_content)
        
        # Check cache first - if we have a cached result, use it immediately
        cached_result = self.load_cached_result(test_hash)
        if cached_result:
            print(f" Using cached result for {test_name}_VS_{reference_name}")
            return cached_result
        
        # No cache found, run validation
        try:
            result = calc_codebleu(
                references=[[reference_content]],
                predictions=[test_content],
                lang="solidity",
                weights=(0.25, 0.25, 0.25, 0.25)
            )
            
            # Extract CodeBLEU metrics
            codebleu_score = result.get("codebleu", 0)
            ngram_match = result.get("ngram_match_score", 0)
            weighted_ngram = result.get("weighted_ngram_match_score", 0)
            syntax_match = result.get("syntax_match_score", 0)
            dataflow_match = result.get("dataflow_match_score", 0)
            
            # Calculate additional metrics (ROUGE-4, METEOR, BLEU)
            additional_metrics = {}
            if METRICS_AVAILABLE and metrics_tester:
                try:
                    rouge_result = metrics_tester.calculate_rouge_4(reference_content, test_content)
                    meteor_result = metrics_tester.calculate_meteor(reference_content, test_content)
                    bleu_result = metrics_tester.calculate_bleu(reference_content, test_content)
                    
                    additional_metrics = {
                        "rouge_4_f1": rouge_result.get("rouge_4_f1", 0),
                        "rouge_4_precision": rouge_result.get("rouge_4_precision", 0),
                        "rouge_4_recall": rouge_result.get("rouge_4_recall", 0),
                        "meteor": meteor_result.get("meteor_score", 0),
                        "bleu": bleu_result.get("bleu_overall", 0)
                    }
                except Exception as e:
                    print(f"   Warning: Could not calculate additional metrics: {e}")
                    additional_metrics = {
                        "rouge_4_f1": 0,
                        "meteor": 0,
                        "bleu": 0
                    }
            
            # Classify contracts using AI
            test_classification = classify_solidity_contract(test_content)
            reference_classification = classify_solidity_contract(reference_content)
            
            # Determine the primary contract type for this comparison
            primary_contract_type = self._determine_primary_contract_type(
                test_classification, reference_classification, test_name, reference_name
            )
            
            # Create result structure with all metrics
            validation_result = {
                "codebleu_score": codebleu_score,
                "ngram_match": ngram_match,
                "weighted_ngram": weighted_ngram,
                "syntax_match": syntax_match,
                "dataflow_match": dataflow_match,
                "rouge_4_f1": additional_metrics.get("rouge_4_f1", 0),
                "meteor": additional_metrics.get("meteor", 0),
                "bleu": additional_metrics.get("bleu", 0),
                "validation_status": self.interpret_score(codebleu_score)
            }
            
            # Generate diff and explanation
            diff = self.get_unified_diff(reference_content, test_content, reference_name, test_name)
            score_explanation = self.explain_score(codebleu_score, ngram_match, weighted_ngram, syntax_match, dataflow_match)
            
            # Create full result with enhanced metadata
            full_result = {
                "metadata": {
                    "timestamp": datetime.now().isoformat(),
                    "validation_type": f"{test_name}_VS_{reference_name}",
                    "contract_type": primary_contract_type,
                    "test_contract_type": test_classification.get("contract_type", "unknown"),
                    "reference_contract_type": reference_classification.get("contract_type", "unknown"),
                    "test_contract_display_name": test_classification.get("display_name", "Unknown"),
                    "reference_contract_display_name": reference_classification.get("display_name", "Unknown"),
                    "classification_confidence": max(
                        test_classification.get("confidence", 0),
                        reference_classification.get("confidence", 0)
                    ),
                    "result_id": str(uuid.uuid4())[:8],
                    "cache_hash": test_hash,
                    "cached": False
                },
                "test_contract_validation": validation_result,
                "contract_classifications": {
                    "test_contract": test_classification,
                    "reference_contract": reference_classification
                },
                "files": {
                    "test_contract": test_content,
                    "reference_contracts": {
                        f"reference_contract_0.sol": reference_content
                    }
                },
                "diff": diff,
                "score_explanation": score_explanation
            }
            
            # Save new result
            timestamp = datetime.now().isoformat().replace(':', '').replace('-', '').replace('.', '')
            filename = f"pair_{test_name}_VS_{reference_name}_{timestamp}_{test_hash}.json"
            result_path = self.results_dir / filename
            
            with open(result_path, "w", encoding="utf-8") as f:
                json.dump(full_result, f, indent=2, ensure_ascii=False)
            
            # Save to cache
            self.save_cached_result(test_hash, full_result)
            
            print(f" Generated new result: {filename}")
            print(f"   📋 Contract Types: {test_classification.get('display_name', 'Unknown')} vs {reference_classification.get('display_name', 'Unknown')}")
            return full_result
                
        except Exception as e:
            print(f" Error in validation {test_name}_VS_{reference_name}: {e}")
            return None
    
    def _determine_primary_contract_type(self, test_classification: dict, reference_classification: dict, 
                                       test_name: str, reference_name: str) -> str:
        """Determine the primary contract type for filtering purposes."""
        
        # If both contracts have the same type and high confidence, use that
        if (test_classification.get("contract_type") == reference_classification.get("contract_type") and
            test_classification.get("confidence", 0) > 0.7 and reference_classification.get("confidence", 0) > 0.7):
            return test_classification.get("contract_type", "unknown")
        
        # If one has higher confidence, use that
        test_confidence = test_classification.get("confidence", 0)
        ref_confidence = reference_classification.get("confidence", 0)
        
        if test_confidence > ref_confidence and test_confidence > 0.6:
            return test_classification.get("contract_type", "unknown")
        elif ref_confidence > 0.6:
            return reference_classification.get("contract_type", "unknown")
        
        # Try to infer from filenames
        filename_type = self._infer_type_from_filename(test_name, reference_name)
        if filename_type:
            return filename_type
        
        # Default to unknown
        return "unknown"
    
    def _infer_type_from_filename(self, test_name: str, reference_name: str) -> str:
        """Infer contract type from filename patterns."""
        
        # Check for common patterns in filenames
        combined_name = f"{test_name}_{reference_name}".lower()
        
        # Check for token-related patterns
        if any(keyword in combined_name for keyword in ["token", "erc20", "erc721", "erc1155", "nft"]):
            return "token_contracts"
        
        # Check for advanced/DeFi patterns
        if any(keyword in combined_name for keyword in ["defi", "lending", "amm", "dao", "governance", "auction", "staking", "yield"]):
            return "advanced_contracts"
        
        # Check for complex patterns
        if any(keyword in combined_name for keyword in ["complex", "sophisticated", "governance", "multisig", "auction"]):
            return "complex_contracts"
        
        # Check for basic/utility patterns
        if any(keyword in combined_name for keyword in ["basic", "simple", "utility", "sample"]):
            return "basic_contracts"
        
        # Check for specific sample patterns
        if "sample_" in combined_name:
            # Try to infer from sample numbers or patterns
            if any(str(i) in combined_name for i in range(0, 50)):  # Lower sample numbers often basic
                return "basic_contracts"
            elif any(str(i) in combined_name for i in range(50, 100)):  # Higher sample numbers often more complex
                return "complex_contracts"
        
        # Default to basic contracts for unknown patterns
        return "basic_contracts"
    
    def run_all_validations(self) -> list:
        """Run all validation scenarios for bachelor thesis."""
        results = []
        
        print("🚀 Running Comprehensive CodeBLEU Validations for Bachelor Thesis")
        print("=" * 70)
        
        # 1. Basic contract validations against all dataset categories
        main_test = self.validation_dir / "test_basic_contract.sol"
        if main_test.exists():
            print("\n📋 Running basic contract validations against all dataset categories...")
            with open(main_test, encoding="utf-8") as f:
                test_content = f.read()
            
            # Test against all dataset categories
            dataset_categories = [
                "basic_contracts",
                "advanced_contracts", 
                "complex_contracts",
                "token_contracts",
                "section_3_tests"
            ]
            
            for category in dataset_categories:
                category_dir = self.dataset_dir / category
                if category_dir.exists():
                    print(f"  🔍 Testing against {category}/...")
                    for ref_path in sorted([f for f in category_dir.glob("*.sol") if f.is_file()]):
                        ref_name = f"{category}_{ref_path.stem}"
                        with open(ref_path, encoding="utf-8") as f:
                            ref_content = f.read()
                        
                        result = self.run_single_validation(
                            test_content, ref_content, 
                            "test_basic_contract.sol", ref_name
                        )
                        if result:
                            results.append(result)
        
        # 2. AST validations
        ast_hyp = self.validation_dir / "ast_hyp.sol"
        ast_ref = self.validation_dir / "ast_ref.sol"
        if ast_hyp.exists() and ast_ref.exists():
            print("\n📋 Running AST validations...")
            with open(ast_hyp, encoding="utf-8") as f:
                ast_hyp_content = f.read()
            with open(ast_ref, encoding="utf-8") as f:
                ast_ref_content = f.read()
            
            result = self.run_single_validation(
                ast_hyp_content, ast_ref_content,
                "ast_hyp.sol", "ast_ref.sol"
            )
            if result:
                results.append(result)
        
        # 3. DataFlow validations
        df_ref = self.validation_dir / "df_ref.sol"
        if df_ref.exists():
            print("\n📋 Running DataFlow validations...")
            with open(df_ref, encoding="utf-8") as f:
                df_ref_content = f.read()
            
            for hyp_name in ["df_hyp_bad.sol", "df_hyp_good.sol", "df_hyp.sol"]:
                hyp_path = self.validation_dir / hyp_name
                if hyp_path.exists():
                    with open(hyp_path, encoding="utf-8") as f:
                        hyp_content = f.read()
                    
                    result = self.run_single_validation(
                        hyp_content, df_ref_content,
                        hyp_name, "df_ref.sol"
                    )
                    if result:
                        results.append(result)
        
        # 4. New comprehensive test cases (if they exist)
        print("\n📋 Running comprehensive test cases...")
        
        # Syntax-focused tests
        syntax_tests = [
            ("syntax_inheritance.sol", "syntax_inheritance_ref.sol"),
            ("syntax_events.sol", "syntax_events_ref.sol")
        ]
        
        for hyp_name, ref_name in syntax_tests:
            hyp_path = self.validation_dir / hyp_name
            ref_path = self.validation_dir / ref_name
            if hyp_path.exists() and ref_path.exists():
                with open(hyp_path, encoding="utf-8") as f:
                    hyp_content = f.read()
                with open(ref_path, encoding="utf-8") as f:
                    ref_content = f.read()
                
                result = self.run_single_validation(
                    hyp_content, ref_content,
                    hyp_name, ref_name
                )
                if result:
                    results.append(result)
        
        # Dataflow-focused tests
        dataflow_tests = [
            ("dataflow_complex.sol", "dataflow_complex_ref.sol"),
            ("dataflow_state.sol", "dataflow_state_ref.sol")
        ]
        
        for hyp_name, ref_name in dataflow_tests:
            hyp_path = self.validation_dir / hyp_name
            ref_path = self.validation_dir / ref_name
            if hyp_path.exists() and ref_path.exists():
                with open(hyp_path, encoding="utf-8") as f:
                    hyp_content = f.read()
                with open(ref_path, encoding="utf-8") as f:
                    ref_content = f.read()
                
                result = self.run_single_validation(
                    hyp_content, ref_content,
                    hyp_name, ref_name
                )
                if result:
                    results.append(result)
        
        # Token contract tests
        token_tests = [
            ("token_erc20.sol", "token_erc20_ref.sol")
        ]
        
        for hyp_name, ref_name in token_tests:
            hyp_path = self.validation_dir / hyp_name
            ref_path = self.validation_dir / ref_name
            if hyp_path.exists() and ref_path.exists():
                with open(hyp_path, encoding="utf-8") as f:
                    hyp_content = f.read()
                with open(ref_path, encoding="utf-8") as f:
                    ref_content = f.read()
                
                result = self.run_single_validation(
                    hyp_content, ref_content,
                    hyp_name, ref_name
                )
                if result:
                    results.append(result)
        
        # Complex contract tests
        complex_tests = [
            ("complex_multicontract.sol", "complex_multicontract_ref.sol")
        ]
        
        for hyp_name, ref_name in complex_tests:
            hyp_path = self.validation_dir / hyp_name
            ref_path = self.validation_dir / ref_name
            if hyp_path.exists() and ref_path.exists():
                with open(hyp_path, encoding="utf-8") as f:
                    hyp_content = f.read()
                with open(ref_path, encoding="utf-8") as f:
                    ref_content = f.read()
                
                result = self.run_single_validation(
                    hyp_content, ref_content,
                    hyp_name, ref_name
                )
                if result:
                    results.append(result)

        # Advanced contracts cross-validation
        print("\n📋 Running advanced contracts cross-validation...")
        advanced_samples = [
            ("advanced_sample_002", "advanced_sample_005")
        ]
        
        for sample1, sample2 in advanced_samples:
            sample1_path = Path(__file__).parent / "dataset" / "advanced_contracts" / f"{sample1.split('_', 1)[1]}.sol"
            sample2_path = Path(__file__).parent / "dataset" / "advanced_contracts" / f"{sample2.split('_', 1)[1]}.sol"
            
            if sample1_path.exists() and sample2_path.exists():
                with open(sample1_path, encoding="utf-8") as f:
                    sample1_content = f.read()
                with open(sample2_path, encoding="utf-8") as f:
                    sample2_content = f.read()
                
                # Validate sample1 against sample2
                result1 = self.run_single_validation(
                    sample1_content, sample2_content,
                    sample1, sample2
                )
                if result1:
                    results.append(result1)
                
        
        print(f"\n✅ Completed {len(results)} comprehensive validations")
        print(f"📊 Validation Summary:")
        print(f"   - Basic contracts: {len([r for r in results if 'test_basic_contract.sol' in r['metadata']['validation_type']])}")
        print(f"   - AST tests: {len([r for r in results if 'ast_' in r['metadata']['validation_type']])}")
        print(f"   - DataFlow tests: {len([r for r in results if 'df_' in r['metadata']['validation_type']])}")
        print(f"   - Syntax tests: {len([r for r in results if 'syntax_' in r['metadata']['validation_type']])}")
        print(f"   - Token tests: {len([r for r in results if 'token_' in r['metadata']['validation_type']])}")
        print(f"   - Complex tests: {len([r for r in results if 'complex_' in r['metadata']['validation_type']])}")
        
        return results

class CodeBLEURequestHandler(SimpleHTTPRequestHandler):
    """Custom request handler for serving CodeBLEU dashboard."""
    
    def __init__(self, *args, **kwargs):
        # Set the directory to serve from
        os.chdir(Path(__file__).parent)
        super().__init__(*args, **kwargs)
    
    def end_headers(self):
        # Add CORS headers for development
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        super().end_headers()
    
    def do_GET(self):
        # Handle API requests for results
        if self.path.startswith('/api/results'):
            self.handle_api_results()
            return
        
        # Handle directory listing for results
        if self.path.startswith('/results/'):
            self.handle_results_listing()
            return
        
        # Handle contract types API
        if self.path.startswith('/api/contract-types'):
            self.handle_contract_types()
            return
        
        # Serve static files normally
        super().do_GET()
    
    def do_POST(self):
        """Handle POST requests for file uploads and processing."""
        if self.path.startswith('/api/upload'):
            self.handle_file_upload()
            return
        
        # Default response for unknown POST endpoints
        self.send_error_response("Unknown endpoint")
    
    def do_OPTIONS(self):
        """Handle preflight requests for CORS."""
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, DELETE, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        self.end_headers()
    
    def do_DELETE(self):
        """Handle DELETE requests for result deletion."""
        if self.path.startswith('/api/delete/'):
            self.handle_delete_result()
            return
        
        # Default response for unknown DELETE endpoints
        self.send_error_response("Unknown endpoint")
    
    def handle_api_results(self):
        """Handle API requests for results data."""
        try:
            results_dir = Path("results")
            if not results_dir.exists():
                self.send_json_response([])
                return
            
            results = []
            for file_path in results_dir.glob("*.json"):
                # Skip cache files - only load actual result files
                if file_path.name.startswith("cache_"):
                    continue
                    
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        result = json.load(f)
                        results.append(result)
                except Exception as e:
                    print(f"Error loading {file_path}: {e}")
            
            # Sort by timestamp (newest first)
            results.sort(key=lambda x: x.get("metadata", {}).get("timestamp", ""), reverse=True)
            
            self.send_json_response(results)
            
        except Exception as e:
            self.send_error_response(f"Error loading results: {e}")
    
    def handle_results_listing(self):
        """Handle directory listing for results."""
        try:
            results_dir = Path("results")
            if not results_dir.exists():
                self.send_json_response([])
                return
            
            files = []
            for file_path in results_dir.glob("*.json"):
                # Skip cache files - only list actual result files
                if file_path.name.startswith("cache_"):
                    continue
                    
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        result = json.load(f)
                        files.append({
                            "filename": file_path.name,
                            "metadata": result.get("metadata", {}),
                            "size": file_path.stat().st_size
                        })
                except Exception as e:
                    print(f"Error reading {file_path}: {e}")
            
            # Sort by timestamp (newest first)
            files.sort(key=lambda x: x.get("metadata", {}).get("timestamp", ""), reverse=True)
            
            self.send_json_response(files)
            
        except Exception as e:
            self.send_error_response(f"Error listing results: {e}")
    
    def handle_contract_types(self):
        """Handle API requests for contract types."""
        try:
            contract_types = get_contract_types()
            self.send_json_response(contract_types)
        except Exception as e:
            self.send_error_response(f"Error loading contract types: {e}")
    
    def send_json_response(self, data):
        """Send JSON response."""
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps(data, indent=2).encode('utf-8'))
    
    def send_error_response(self, message):
        """Send error response."""
        self.send_response(500)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps({"error": message}).encode('utf-8'))
    
    def handle_file_upload(self):
        """Handle file upload and processing."""
        try:
            # Get content length
            content_length = int(self.headers.get('Content-Length', 0))
            if content_length == 0:
                self.send_error_response("No content received")
                return
            
            # Read the raw POST data
            post_data = self.rfile.read(content_length)
            
            # Parse JSON data (simpler approach for now)
            try:
                data = json.loads(post_data.decode('utf-8'))
                candidate_file = data.get('candidate_file')
                reference_file = data.get('reference_file')
                candidate_filename = data.get('candidate_filename', 'candidate.sol')
                reference_filename = data.get('reference_filename', 'reference.sol')
            except json.JSONDecodeError:
                self.send_error_response("Invalid JSON data received")
                return
            
            # Validate that both files are provided
            if not candidate_file or not reference_file:
                self.send_error_response("Both candidate and reference files are required")
                return
            
            # Validate file content (basic Solidity validation)
            if not self.is_valid_solidity(candidate_file):
                self.send_error_response("Candidate file is not a valid Solidity contract")
                return
            
            if not self.is_valid_solidity(reference_file):
                self.send_error_response("Reference file is not a valid Solidity contract")
                return
            
            # Process the files using the existing validation logic
            runner = ValidationRunner()
            result = runner.run_single_validation(
                test_content=candidate_file,
                reference_content=reference_file,
                test_name=candidate_filename,
                reference_name=reference_filename
            )
            
            if result:
                # Return the result as JSON
                self.send_json_response(result)
            else:
                self.send_error_response("Failed to process the uploaded files")
                
        except Exception as e:
            print(f"Error processing file upload: {e}")
            self.send_error_response(f"Error processing files: {str(e)}")
    
    def is_valid_solidity(self, content):
        """Basic validation to check if content looks like Solidity code."""
        if not content or not isinstance(content, str):
            return False
        
        content = content.strip()
        if len(content) < 10:  # Too short to be a valid contract
            return False
        
        # Check for basic Solidity keywords
        solidity_keywords = ['contract', 'function', 'public', 'private', 'internal', 'external', 'view', 'pure']
        content_lower = content.lower()
        
        # Must contain at least one contract keyword
        if not any(keyword in content_lower for keyword in solidity_keywords):
            return False
        
        # Must contain opening and closing braces (basic structure)
        if content.count('{') == 0 or content.count('}') == 0:
            return False
        
        return True
    
    def handle_delete_result(self):
        """Handle deletion of a validation result."""
        try:
            # Extract result ID from path
            result_id = self.path.split('/api/delete/')[-1]
            if not result_id:
                self.send_error_response("Result ID is required")
                return
            
            results_dir = Path("results")
            if not results_dir.exists():
                self.send_error_response("Results directory not found")
                return
            
            # Find the result file by ID
            result_file = None
            cache_file = None
            
            for file_path in results_dir.glob("*.json"):
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        result = json.load(f)
                        if result.get("metadata", {}).get("result_id") == result_id:
                            result_file = file_path
                            # Also find the associated cache file
                            cache_hash = result.get("metadata", {}).get("cache_hash")
                            if cache_hash:
                                cache_file = results_dir / f"cache_{cache_hash}.json"
                            break
                except Exception as e:
                    print(f"Error reading {file_path}: {e}")
                    continue
            
            if not result_file:
                self.send_error_response(f"Result with ID {result_id} not found")
                return
            
            # Delete the result file
            try:
                result_file.unlink()
                print(f"Deleted result file: {result_file}")
            except Exception as e:
                print(f"Error deleting result file: {e}")
                self.send_error_response(f"Failed to delete result file: {e}")
                return
            
            # Delete the cache file if it exists
            if cache_file and cache_file.exists():
                try:
                    cache_file.unlink()
                    print(f"Deleted cache file: {cache_file}")
                except Exception as e:
                    print(f"Error deleting cache file: {e}")
                    # Don't fail the request if cache deletion fails
            
            # Return success response
            self.send_json_response({"message": "Result deleted successfully"})
            
        except Exception as e:
            print(f"Error in handle_delete_result: {e}")
            self.send_error_response(f"Error deleting result: {str(e)}")

class WebServer:
    """Web server for serving the CodeBLEU dashboard."""
    
    def __init__(self, host='localhost', port=8000):
        self.host = host
        self.port = port
        self.server = None
        self.server_thread = None
    
    def start(self):
        """Start the web server."""
        try:
            # Create server
            self.server = HTTPServer((self.host, self.port), CodeBLEURequestHandler)
            
            print(f"🚀 Starting CodeBLEU Web Server...")
            print(f"📍 Server running at: http://{self.host}:{self.port}")
            print(f"📊 Dashboard: http://{self.host}:{self.port}/reports/dashboard.html")
            print(f"📁 Results API: http://{self.host}:{self.port}/api/results")
            print(f"⏹️  Press Ctrl+C to stop the server")
            print("-" * 60)
            
            # Start server in a separate thread
            self.server_thread = threading.Thread(target=self.server.serve_forever)
            self.server_thread.daemon = True
            self.server_thread.start()
            
            # Open browser automatically
            self.open_browser()
            
            # Keep main thread alive
            try:
                while True:
                    time.sleep(1)
            except KeyboardInterrupt:
                self.stop()
                
        except Exception as e:
            print(f" Error starting server: {e}")
            sys.exit(1)
    
    def stop(self):
        """Stop the web server."""
        if self.server:
            print("\n Stopping server...")
            self.server.shutdown()
            self.server.server_close()
            print(" Server stopped")
    
    def open_browser(self):
        """Open the dashboard in the default browser."""
        try:
            dashboard_url = f"http://{self.host}:{self.port}/reports/dashboard.html"
            print(f" Opening dashboard in browser: {dashboard_url}")
            webbrowser.open(dashboard_url)
        except Exception as e:
            print(f"  Could not open browser automatically: {e}")
            print(f"   Please open manually: http://{self.host}:{self.port}/reports/dashboard.html")

def main():
    """Main function with argument parsing."""
    parser = argparse.ArgumentParser(
        description="Unified CodeBLEU Validation Runner",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Start web server only (manual upload/compare)
  python run_validation.py --server
  
  # Run predefined validations and start web server
  python run_validation.py --server --run-validations
  
  # Run predefined validations only (no server)
  python run_validation.py --run-validations
  
  # Start server on custom port
  python run_validation.py --server --port 8080
  
  # Start server in background
  python run_validation.py --server --background
        """
    )
    
    parser.add_argument(
        "--server", 
        action="store_true",
        help="Start web server after running validations"
    )
    
    parser.add_argument(
        "--port", 
        type=int, 
        default=8000,
        help="Port for web server (default: 8000)"
    )
    
    parser.add_argument(
        "--host", 
        default="localhost",
        help="Host for web server (default: localhost)"
    )
    
    parser.add_argument(
        "--background", 
        action="store_true",
        help="Run server in background (don't block)"
    )
    
    parser.add_argument(
        "--no-cache", 
        action="store_true",
        help="Disable result caching"
    )
    
    parser.add_argument(
        "--run-validations", 
        action="store_true",
        help="Run predefined validations (otherwise only start web server)"
    )
    
    args = parser.parse_args()
    
    # Initialize runner
    runner = ValidationRunner()
    
    # Only run validations if explicitly requested
    if args.run_validations:
        print("🚀 Running predefined validations...")
        results = runner.run_all_validations()
        print(f"\n📊 Validation Summary:")
        print(f"   Total results: {len(results)}")
        print(f"   Results directory: {runner.results_dir}")
    else:
        print("🌐 Starting web server without running predefined validations")
        print("   Upload contracts manually via the web interface")
        print(f"   Results directory: {runner.results_dir}")
    
    # Start web server if requested
    if args.server:
        server = WebServer(args.host, args.port)
        
        if args.background:
            # Start server in background
            server_thread = threading.Thread(target=server.start)
            server_thread.daemon = True
            server_thread.start()
            print(f"🌐 Web server started in background at http://{args.host}:{args.port}")
            print("   Use Ctrl+C to stop the server")
        else:
            # Start server in foreground
            server.start()

if __name__ == "__main__":
    main() 