#!/usr/bin/env python3
"""
Simple CodeBLEU test script that can be run from the terminal
"""

import sys
from pathlib import Path

# Add the codebleu package to the path
sys.path.append(str(Path(__file__).parent / "codebleu-main"))

try:
    from codebleu import calc_codebleu, AVAILABLE_LANGS
    print(f"✅ CodeBLEU imported successfully")
    print(f"Available languages: {AVAILABLE_LANGS}")
except ImportError as e:
    print(f"❌ Error importing CodeBLEU: {e}")
    sys.exit(1)

def test_simple_codebleu():
    """Test CodeBLEU with simple code samples."""
    
    # Simple test cases
    test_code = """
    pragma solidity ^0.8.0;
    
    contract SimpleStorage {
        uint256 private storedData;
        
        function set(uint256 x) public {
            storedData = x;
        }
        
        function get() public view returns (uint256) {
            return storedData;
        }
    }
    """
    
    reference_code = """
    pragma solidity ^0.8.0;
    
    contract Storage {
        uint256 private data;
        
        function store(uint256 x) public {
            data = x;
        }
        
        function retrieve() public view returns (uint256) {
            return data;
        }
    }
    """
    
    print("\n🧪 Testing CodeBLEU with simple Solidity code...")
    
    result = calc_codebleu(
        references=[[reference_code]],
        predictions=[test_code],
        lang="solidity",
        weights=(0.25, 0.25, 0.25, 0.25)
    )
    
    print("✅ CodeBLEU calculation successful!")
    
    # Extract all metrics
    metrics = {
        "codebleu": result.get("codebleu", 0),
        "ngram_match": result.get("ngram_match_score", 0),
        "weighted_ngram": result.get("weighted_ngram_match_score", 0),
        "syntax_match": result.get("syntax_match_score", 0),
        "dataflow_match": result.get("dataflow_match_score", 0)
    }
    
    print("\n📊 Detailed Metrics:")
    for metric, value in metrics.items():
        print(f"  {metric}: {value:.4f}")
        
    return result

def test_with_actual_files():
    """Test with actual files from the dataset."""
    
    print("\n🧪 Testing CodeBLEU with actual dataset files...")
    
    # Load test contract
    test_file = Path("experiments/validation_dataset/test_basic_contract.sol")
    if not test_file.exists():
        print(f"❌ Test file not found: {test_file}")
        return None
    
    with open(test_file, 'r', encoding='utf-8') as f:
        test_content = f.read()
    
    # Load reference contracts
    ref_dir = Path("experiments/dataset/basic_contracts")
    if not ref_dir.exists():
        print(f"❌ Reference directory not found: {ref_dir}")
        return None
    
    reference_contents = []
    for ref_file in ref_dir.glob("*.sol"):
        with open(ref_file, 'r', encoding='utf-8') as f:
            reference_contents.append(f.read())
    
    if not reference_contents:
        print("❌ No reference contracts found")
        return None
    
    print(f"📁 Loaded {len(reference_contents)} reference contracts")
    
    result = calc_codebleu(
        references=[reference_contents],
        predictions=[test_content],
        lang="solidity",
        weights=(0.25, 0.25, 0.25, 0.25)
    )
    
    print("✅ CodeBLEU calculation with actual files successful!")
    
    # Extract all metrics
    metrics = {
        "codebleu": result.get("codebleu", 0),
        "ngram_match": result.get("ngram_match_score", 0),
        "weighted_ngram": result.get("weighted_ngram_match_score", 0),
        "syntax_match": result.get("syntax_match_score", 0),
        "dataflow_match": result.get("dataflow_match_score", 0)
    }
    
    print("\n📊 Detailed Metrics:")
    for metric, value in metrics.items():
        print(f"  {metric}: {value:.4f}")
        
    return result

def main():
    """Main test function."""
    print("🚀 CodeBLEU Test")
    print("=" * 50)
    
    # Test 1: Simple code
    simple_result = test_simple_codebleu()
    
    # Test 2: Actual files
    actual_result = test_with_actual_files()
    
    print("\n" + "=" * 50)
    print("SUMMARY")
    print("=" * 50)
    
    if simple_result:
        print("✅ Simple test: PASSED")
    else:
        print("❌ Simple test: FAILED")
    
    if actual_result:
        print("✅ Actual files test: PASSED")
    else:
        print("❌ Actual files test: FAILED")

if __name__ == "__main__":
    main() 