#!/usr/bin/env python3
"""
Test CodeBLEU functionality with improved error handling and clear output
"""

import sys
from pathlib import Path

# Add the codebleu package to the path
sys.path.append(str(Path(__file__).parent.parent.parent / "codebleu-main"))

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
    
    # Get the correct paths relative to the test file location
    test_dir = Path(__file__).parent.parent
    test_file = test_dir / "validation_dataset" / "test_basic_contract.sol"
    if not test_file.exists():
        print(f"❌ Test file not found: {test_file}")
        return None
    
    with open(test_file, 'r', encoding='utf-8') as f:
        test_content = f.read()
    
    # Load reference contracts
    ref_dir = test_dir / "dataset" / "basic_contracts"
    if not ref_dir.exists():
        print(f"❌ Reference directory not found: {ref_dir}")
        return None
    
    reference_files = list(ref_dir.glob("*.sol"))
    if not reference_files:
        print("❌ No reference contracts found")
        return None
    
    print(f"📁 Found {len(reference_files)} reference contracts")
    
    results = []
    
    # Test against each reference file individually
    for i, ref_file in enumerate(reference_files, 1):
        print(f"\n{'='*60}")
        print(f"🔬 TEST {i}/{len(reference_files)}: {ref_file.name}")
        print(f"{'='*60}")
        
        with open(ref_file, 'r', encoding='utf-8') as f:
            reference_content = f.read()
        
        print(f"📄 Reference: {ref_file.name}")
        print(f"📄 Test: test_basic_contract.sol")
        
        result = calc_codebleu(
            references=[[reference_content]],
            predictions=[test_content],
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
        
        results.append({
            "reference_file": ref_file.name,
            "metrics": metrics
        })
    
    print(f"\n{'='*60}")
    print(f"📋 SUMMARY: All {len(reference_files)} tests completed")
    print(f"{'='*60}")
    
    for i, result in enumerate(results, 1):
        print(f"Test {i}: {result['reference_file']} - CodeBLEU: {result['metrics']['codebleu']:.4f}")
    
    return results

def test_custom_weights():
    """Test CodeBLEU with custom weights focusing on BLEU and weighted n-gram."""
    
    print("\n🧪 Testing CodeBLEU with custom weights...")
    
    test_code = """
    pragma solidity ^0.8.0;
    
    contract Token {
        string public name;
        string public symbol;
        uint8 public decimals;
        uint256 public totalSupply;
        mapping(address => uint256) public balanceOf;
        
        constructor(string memory _name, string memory _symbol) {
            name = _name;
            symbol = _symbol;
            decimals = 18;
        }
    }
    """
    
    reference_code = """
    pragma solidity ^0.8.0;
    
    contract ERC20 {
        string public name;
        string public symbol;
        uint8 public decimals;
        uint256 public totalSupply;
        mapping(address => uint256) public balanceOf;
        
        constructor(string memory _name, string memory _symbol) {
            name = _name;
            symbol = _symbol;
            decimals = 18;
        }
    }
    """
    
    # Custom weights: focus on BLEU and weighted n-gram, ignore syntax and dataflow
    custom_weights = (0.5, 0.5, 0.0, 0.0)
    
    result = calc_codebleu(
        references=[[reference_code]],
        predictions=[test_code],
        lang="solidity",
        weights=custom_weights
    )
    
    print("✅ CodeBLEU calculation with custom weights successful!")
    
    # Extract all metrics
    metrics = {
        "codebleu": result.get("codebleu", 0),
        "ngram_match": result.get("ngram_match_score", 0),
        "weighted_ngram": result.get("weighted_ngram_match_score", 0),
        "syntax_match": result.get("syntax_match_score", 0),
        "dataflow_match": result.get("dataflow_match_score", 0)
    }
    
    print("\n📊 Detailed Metrics (Custom Weights):")
    for metric, value in metrics.items():
        print(f"  {metric}: {value:.4f}")
        
    return result

def main():
    """Main test function."""
    print("🚀 CodeBLEU Comprehensive Test")
    print("=" * 50)
    
    # Test 1: Simple code
    simple_result = test_simple_codebleu()
    
    # Test 2: Actual files
    actual_result = test_with_actual_files()
    
    # Test 3: Custom weights
    custom_result = test_custom_weights()
    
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
        
    if custom_result:
        print("✅ Custom weights test: PASSED")
    else:
        print("❌ Custom weights test: FAILED")

if __name__ == "__main__":
    main()