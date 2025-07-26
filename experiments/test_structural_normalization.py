#!/usr/bin/env python3
"""
Test script for structural normalization improvements in CodeBLEU.
This script tests the enhanced dataflow matching with structural normalization.
"""

import sys
import os
sys.path.append('../codebleu-main')

from codebleu import calc_codebleu

def test_structural_normalization():
    """Test structural normalization with various Solidity code patterns."""
    
    print("🧪 Testing Structural Normalization Improvements")
    print("=" * 60)
    
    # Test Case 1: Intermediate variable elimination
    print("\n📋 Test Case 1: Intermediate Variable Elimination")
    print("-" * 40)
    
    code1 = """
    pragma solidity ^0.8.0;
    contract Test {
        function avg(uint a, uint b) public pure returns (uint) {
            uint sum = a + b;
            return sum / 2;
        }
    }
    """
    
    code2 = """
    pragma solidity ^0.8.0;
    contract Test {
        function avg(uint a, uint b) public pure returns (uint) {
            return (a + b) / 2;
        }
    }
    """
    
    try:
        result = calc_codebleu([code1], [code2], lang="solidity")
        print(f"DataFlow Match: {result.get('dataflow_match_score', 0.0):.4f}")
        print(f"Syntax Match: {result.get('syntax_match_score', 0.0):.4f}")
        print(f"Overall CodeBLEU: {result.get('codebleu_score', 0.0):.4f}")
    except Exception as e:
        print(f"Error in Test Case 1: {e}")
    
    # Test Case 2: Commutative operations
    print("\n📋 Test Case 2: Commutative Operations")
    print("-" * 40)
    
    code3 = """
    pragma solidity ^0.8.0;
    contract Test {
        function add(uint a, uint b) public pure returns (uint) {
            return a + b;
        }
    }
    """
    
    code4 = """
    pragma solidity ^0.8.0;
    contract Test {
        function add(uint a, uint b) public pure returns (uint) {
            return b + a;
        }
    }
    """
    
    try:
        result = calc_codebleu([code3], [code4], lang="solidity")
        print(f"DataFlow Match: {result.get('dataflow_match_score', 0.0):.4f}")
        print(f"Syntax Match: {result.get('syntax_match_score', 0.0):.4f}")
        print(f"Overall CodeBLEU: {result.get('codebleu_score', 0.0):.4f}")
    except Exception as e:
        print(f"Error in Test Case 2: {e}")
    
    # Test Case 3: Parentheses normalization
    print("\n📋 Test Case 3: Parentheses Normalization")
    print("-" * 40)
    
    code5 = """
    pragma solidity ^0.8.0;
    contract Test {
        function calc(uint a, uint b) public pure returns (uint) {
            return a + b;
        }
    }
    """
    
    code6 = """
    pragma solidity ^0.8.0;
    contract Test {
        function calc(uint a, uint b) public pure returns (uint) {
            return (a + b);
        }
    }
    """
    
    try:
        result = calc_codebleu([code5], [code6], lang="solidity")
        print(f"DataFlow Match: {result.get('dataflow_match_score', 0.0):.4f}")
        print(f"Syntax Match: {result.get('syntax_match_score', 0.0):.4f}")
        print(f"Overall CodeBLEU: {result.get('codebleu_score', 0.0):.4f}")
    except Exception as e:
        print(f"Error in Test Case 3: {e}")
    
    # Test Case 4: Variable naming normalization
    print("\n📋 Test Case 4: Variable Naming Normalization")
    print("-" * 40)
    
    code7 = """
    pragma solidity ^0.8.0;
    contract Test {
        function multiply(uint x, uint y) public pure returns (uint) {
            uint result = x * y;
            return result;
        }
    }
    """
    
    code8 = """
    pragma solidity ^0.8.0;
    contract Test {
        function multiply(uint a, uint b) public pure returns (uint) {
            uint product = a * b;
            return product;
        }
    }
    """
    
    try:
        result = calc_codebleu([code7], [code8], lang="solidity")
        print(f"DataFlow Match: {result.get('dataflow_match_score', 0.0):.4f}")
        print(f"Syntax Match: {result.get('syntax_match_score', 0.0):.4f}")
        print(f"Overall CodeBLEU: {result.get('codebleu_score', 0.0):.4f}")
    except Exception as e:
        print(f"Error in Test Case 4: {e}")
    
    # Test Case 5: Complex structural differences
    print("\n📋 Test Case 5: Complex Structural Differences")
    print("-" * 40)
    
    code9 = """
    pragma solidity ^0.8.0;
    contract Test {
        function complex(uint a, uint b, uint c) public pure returns (uint) {
            uint temp1 = a + b;
            uint temp2 = temp1 * c;
            return temp2;
        }
    }
    """
    
    code10 = """
    pragma solidity ^0.8.0;
    contract Test {
        function complex(uint a, uint b, uint c) public pure returns (uint) {
            return (a + b) * c;
        }
    }
    """
    
    try:
        result = calc_codebleu([code9], [code10], lang="solidity")
        print(f"DataFlow Match: {result.get('dataflow_match_score', 0.0):.4f}")
        print(f"Syntax Match: {result.get('syntax_match_score', 0.0):.4f}")
        print(f"Overall CodeBLEU: {result.get('codebleu_score', 0.0):.4f}")
    except Exception as e:
        print(f"Error in Test Case 5: {e}")
    
    print("\n✅ Structural Normalization Testing Complete!")

def test_original_problem():
    """Test the original problem that motivated the improvements."""
    
    print("\n🎯 Testing Original Problem Case")
    print("=" * 60)
    
    # Original problem: df_hyp_good.sol vs df_ref.sol
    df_hyp_good = """
    function avg(uint a, uint b) public pure returns (uint) {
        return (a + b) / 2;
    }
    """
    
    df_ref = """
    pragma solidity ^0.8.0;
    contract Test {
        function avg(uint a, uint b) public pure returns (uint) {
            uint sum = a + b;
            return sum / 2;
        }
    }
    """
    
    try:
        result = calc_codebleu([df_ref], [df_hyp_good], lang="solidity")
        print(f"Original Problem Results:")
        print(f"  DataFlow Match: {result.get('dataflow_match_score', 0.0):.4f}")
        print(f"  Syntax Match: {result.get('syntax_match_score', 0.0):.4f}")
        print(f"  Overall CodeBLEU: {result.get('codebleu_score', 0.0):.4f}")
        
        # Expected improvements
        print(f"\nExpected Improvements:")
        print(f"  DataFlow Match should be > 0.7 (was ~0.4 before)")
        print(f"  Syntax Match should be > 0.6 (was ~0.5 before)")
        print(f"  Overall CodeBLEU should be > 0.5 (was ~0.3 before)")
    except Exception as e:
        print(f"Error in Original Problem Test: {e}")

if __name__ == "__main__":
    try:
        test_structural_normalization()
        test_original_problem()
    except Exception as e:
        print(f"❌ Error during testing: {e}")
        import traceback
        traceback.print_exc() 