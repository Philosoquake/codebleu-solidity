#!/usr/bin/env python3
"""
CodeBLEU-Solidity Similarity Analysis - Single Entry Point
==========================================================

This script provides a single entry point for running complete code similarity analysis.
It automatically handles:
1. Generating test cases (if needed)
2. Running similarity analysis
3. Saving results
4. Providing comprehensive reports

Usage:
    python run_similarity_analysis.py                    # Full analysis
    python run_similarity_analysis.py --quick            # Quick analysis
    python run_similarity_analysis.py --regenerate       # Force regenerate test cases
    python run_similarity_analysis.py --help             # Show help
"""

import argparse
import sys
from pathlib import Path
from datetime import datetime
from typing import Dict, Any, Optional

# Import our modules
from code_similarity_analyzer import ThesisCodeSimilarityTester
from similarity_test_generator import ThesisTestDataset
from similarity_test_runner import ThesisRunner


class SimilarityAnalysisRunner:
    """Main runner for complete similarity analysis workflow."""
    
    def __init__(self):
        self.base_dir = Path(__file__).parent
        self.test_cases_file = self.base_dir / "similarity_test_cases.json"
        self.results_dir = self.base_dir / "similarity_results"
        self.results_dir.mkdir(exist_ok=True)
        
        # Initialize components
        self.test_generator = ThesisTestDataset()
        self.similarity_tester = ThesisCodeSimilarityTester()
        self.test_runner = ThesisRunner()
        
        print("🚀 CodeBLEU-Solidity Similarity Analysis")
        print("=" * 50)
        print(f"📁 Working directory: {self.base_dir}")
        print(f"📁 Results directory: {self.results_dir}")
        print()
    
    def run_complete_analysis(self, quick_mode: bool = False, regenerate: bool = False) -> Dict[str, Any]:
        """Run complete similarity analysis workflow."""
        
        print("🔄 Starting Complete Similarity Analysis Workflow")
        print("=" * 50)
        
        # Step 1: Check/Generate test cases
        test_cases_ready = self._ensure_test_cases(regenerate)
        if not test_cases_ready:
            print("❌ Failed to prepare test cases. Exiting.")
            return {"error": "Failed to prepare test cases"}
        
        # Step 2: Run analysis
        if quick_mode:
            print("\n⚡ Running Quick Analysis...")
            results = self._run_quick_analysis()
        else:
            print("\n🔍 Running Comprehensive Analysis...")
            results = self._run_comprehensive_analysis()
        
        # Step 3: Save and display results
        self._save_and_display_results(results)
        
        return results
    
    def _ensure_test_cases(self, force_regenerate: bool = False) -> bool:
        """Ensure test cases are available, generate if needed."""
        
        if force_regenerate or not self.test_cases_file.exists():
            print("📋 Generating test cases...")
            try:
                self.test_generator.save_test_cases_to_file()
                print("✅ Test cases generated successfully")
                return True
            except Exception as e:
                print(f"❌ Failed to generate test cases: {e}")
                return False
        else:
            print("✅ Test cases already exist, using existing file")
            return True
    
    def _run_quick_analysis(self) -> Dict[str, Any]:
        """Run quick analysis with core metrics only."""
        
        # Load test cases
        test_cases = self._load_test_cases()
        if not test_cases:
            return {"error": "No test cases available"}
        
        print(f"📊 Running quick analysis on {len(test_cases)} test cases...")
        
        # Run similarity analysis
        results = self.similarity_tester.run_comprehensive_test(test_cases)
        
        return {
            "mode": "quick",
            "test_cases_count": len(test_cases),
            "results": results,
            "timestamp": datetime.now().isoformat()
        }
    
    def _run_comprehensive_analysis(self) -> Dict[str, Any]:
        """Run comprehensive analysis with all features."""
        
        print("🔍 Running comprehensive similarity analysis...")
        
        # Use the existing test runner for comprehensive analysis
        results = self.test_runner.run_similarity_tests("all")
        
        return {
            "mode": "comprehensive",
            "results": results,
            "timestamp": datetime.now().isoformat()
        }
    
    def _load_test_cases(self) -> Optional[list]:
        """Load test cases from JSON file."""
        
        if not self.test_cases_file.exists():
            print("⚠️  No test cases file found")
            return None
        
        try:
            import json
            with open(self.test_cases_file, 'r', encoding='utf-8') as f:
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
            
            return test_cases
            
        except Exception as e:
            print(f"❌ Failed to load test cases: {e}")
            return None
    
    def _save_and_display_results(self, results: Dict[str, Any]):
        """Save results and display summary."""
        
        # Save results
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        filename = f"complete_analysis_{timestamp}.json"
        filepath = self.results_dir / filename
        
        try:
            import json
            with open(filepath, 'w', encoding='utf-8') as f:
                json.dump(results, f, indent=2, ensure_ascii=False)
            print(f"💾 Results saved to: {filepath}")
        except Exception as e:
            print(f"⚠️  Failed to save results: {e}")
        
        # Display summary
        self._display_summary(results)
    
    def _display_summary(self, results: Dict[str, Any]):
        """Display analysis summary."""
        
        print("\n📊 Analysis Summary")
        print("=" * 30)
        
        if "error" in results:
            print(f"❌ Error: {results['error']}")
            return
        
        mode = results.get("mode", "unknown")
        print(f"🔍 Analysis Mode: {mode.title()}")
        print(f"📅 Timestamp: {results.get('timestamp', 'Unknown')}")
        
        if mode == "quick":
            test_count = results.get("test_cases_count", 0)
            print(f"📋 Test Cases Analyzed: {test_count}")
            
            # Show quick metrics summary
            if "results" in results and results["results"]:
                print(f"✅ Analysis completed successfully")
                print(f"📁 Detailed results saved in similarity_results/")
        
        elif mode == "comprehensive":
            if "results" in results:
                print("✅ Comprehensive analysis completed")
                print("📁 Detailed results and reports saved in similarity_results/")
        
        print("\n🎉 Analysis Complete!")
        print("=" * 30)


def main():
    """Main entry point."""
    
    parser = argparse.ArgumentParser(
        description="CodeBLEU-Solidity Similarity Analysis - Single Entry Point",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python run_similarity_analysis.py                    # Full analysis
  python run_similarity_analysis.py --quick            # Quick analysis
  python run_similarity_analysis.py --regenerate      # Force regenerate test cases
  python run_similarity_analysis.py --help             # Show this help
        """
    )
    
    parser.add_argument(
        "--quick",
        action="store_true",
        help="Run quick analysis (faster, core metrics only)"
    )
    
    parser.add_argument(
        "--regenerate",
        action="store_true",
        help="Force regenerate test cases before analysis"
    )
    
    parser.add_argument(
        "--output-dir",
        type=str,
        help="Output directory for results (default: similarity_results)"
    )
    
    args = parser.parse_args()
    
    # Initialize runner
    runner = SimilarityAnalysisRunner()
    
    # Set custom output directory if specified
    if args.output_dir:
        runner.results_dir = Path(args.output_dir)
        runner.results_dir.mkdir(exist_ok=True)
        print(f"📁 Custom output directory: {runner.results_dir}")
    
    # Run analysis
    try:
        results = runner.run_complete_analysis(
            quick_mode=args.quick,
            regenerate=args.regenerate
        )
        
        if "error" in results:
            sys.exit(1)
            
    except KeyboardInterrupt:
        print("\n⚠️  Analysis interrupted by user")
        sys.exit(1)
    except Exception as e:
        print(f"\n❌ Unexpected error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
