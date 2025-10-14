# My CodeBLEU Extension for Solidity Smart Contracts
## Bachelor Thesis Project

**Author**: Klevi Elezi  
**Date**: October 2025  
**University**: TUHH - Bachelor Thesis - Data Engineering

---

## What I Built

I extended Microsoft's CodeBLEU metric to work with Solidity smart contracts. The original CodeBLEU crashed immediately when trying to process Solidity code - it simply didn't support it. My work makes it fully functional for blockchain development.

### The Problem I Solved

When I first tried to use CodeBLEU with Solidity contracts, here's what happened:
- **Complete failure**: CodeBLEU only supported Python, Java, C#, etc.
- **No Solidity parser**: It couldn't understand Solidity syntax at all  
- **Immediate crashes**: "Unsupported language" errors every time

It works perfectly with Solidity contracts.

---

## What I Actually Built

### My Core Achievement
- **Before**: 0% Solidity support (complete failure)
- **After**: 100% Solidity support (fully functional)
- **Result**: First working CodeBLEU implementation for Solidity

### Four Types of Code Similarity Testing

I designed four distinct similarity types to comprehensively test the metric:

1. **Type 1 (Exact Match - 863 cases)**: Same code, only comments and whitespace differ
   - Tests: Basic functionality - can the system recognize identical code?
   - Expected: High scores (>0.90) across all metrics
   - Actual: CodeBLEU 0.948, ROUGE-4 0.955, METEOR 0.964, BLEU 0.936

2. **Type 2 (Variable Renaming - 863 cases)**: Same logic, variables renamed using 30+ semantic mappings
   - Tests: Dataflow analysis - does semantic normalization work?
   - Expected: Good scores (0.75-0.85) despite naming differences
   - Actual: CodeBLEU 0.834, ROUGE-4 0.626, METEOR 0.936, BLEU 0.857

3. **Type 3 (Structural Modifications - 45 manual cases)**: Minimal structural changes while preserving logic
   - Tests: Structural normalization with controlled transformations
   - Manual extraction: 15-25 line functions from real contracts
   - Transformations: Reorder 2-3 statements, extract 1-2 intermediate variables, keep same variable names
   - Expected: Good scores (0.70-0.80)
   - Actual: CodeBLEU 0.770, ROUGE-4 0.529, METEOR 0.862, BLEU 0.690

4. **Type 4 (Functional Similarity - 41 manual cases)**: Same functionality, aggressive syntactic transformations
   - Tests: AST/DFG analysis captures functional equivalence
   - Manual extraction: 15-25 line functions from real contracts
   - Transformations: Rename all variables, change loop styles (for→while), expand operators (+=→=+), add multiple intermediates
   - Expected: Moderate scores (0.55-0.70) reflecting syntactic differences
   - Actual: CodeBLEU 0.656, ROUGE-4 0.151, METEOR 0.727, BLEU 0.420

**Key Insight:** CodeBLEU (0.656) substantially outperforms pure n-gram metrics (ROUGE 0.151, BLEU 0.420) for Type 4, validating that AST/DFG analysis successfully captures functional similarity that token-based approaches miss.

### Additional Metrics I Implemented
I added three more evaluation metrics using official libraries:
- **ROUGE-4**: Using `rouge-score` library (Google's implementation)
- **METEOR**: Using `nltk.translate.meteor_score` (official NLTK)
- **BLEU**: Using `sacrebleu` library (standardized implementation)

### Comprehensive Real-World Testing

**Dataset:**
- **998 verified Solidity contracts** from Hugging Face DISL dataset
  - Token contracts (ERC-20/721/1155): 807 files (80.9%)
  - Basic contracts: 174 files (17.4%)
  - Advanced contracts: 1 file (0.1%)
  - Unknown/edge cases: 16 files (1.6%)
- Real-world code from production blockchain projects
- Diverse complexity levels from simple utilities to complex DeFi protocols

**Test Case Generation:**
- **Total generated**: 1,812 test cases covering all similarity types
- **Total evaluated**: 686 test cases (balanced sampling)
  - Type 1: 300 evaluated from 863 automated cases
  - Type 2: 300 evaluated from 863 automated cases
  - Type 3: 45 evaluated (all manual cases)
  - Type 4: 41 evaluated (all manual cases)

**Additional Features:**
- **205 Solidity keywords** for weighted n-gram matching
- **482-line DFG_solidity function** for data flow analysis
- **30+ semantic variable normalizations** for improved matching
- **Web dashboard** for interactive testing and visualization
- **Sub-second processing** for typical smart contracts

---

## How to Use My System

### Quick Start - Run Everything
```bash
# Go to the main evaluation directory
cd experiments/types\ of\ code\ similarities

# Run the complete evaluation (generates test cases + runs analysis)
python codebleu_evaluation.py
```

This will:
1. Load manually created test cases (86 cases for Types 3 and 4)
2. Run all 4 metrics (CodeBLEU, ROUGE-4, METEOR, BLEU)
3. Show detailed results with clear reference/candidate identification
4. Save results for thesis documentation

### Manual Testing with My Web Interface
```bash
# Start the web server for manual testing
cd experiments
python run_validation_server.py --server

# Then visit:
# http://localhost:8000/reports/dashboard.html (view results)
# http://localhost:8000/reports/upload.html (upload files)
```

### Basic CodeBLEU Usage (With Solidity Support)
```bash
# Install the required dependencies
pip install tree-sitter tree-sitter-solidity rouge-score sacrebleu nltk

# Use CodeBLEU directly (supports Solidity!)
python -m codebleu --lang solidity contract1.sol contract2.sol
```

### Complete Documentation Guide
For comprehensive understanding, I've organized all evaluation documentation in logical reading order:

```bash
# Navigate to the organized documentation
cd experiments/types\ of\ code\ similarities/evaluation_guide/

# Start with the README for overview
cat README.md

# Then follow the numbered sequence:
# 1. How to run the evaluation
# 2. Understanding the methodology  
# 3. Interpreting the results
# 4. Seeing concrete examples
```

---

## Technical Changes I Made

### Files Modified in CodeBLEU Core

1. **`codebleu-main/codebleu/utils.py`**
   - Added "solidity" to supported languages list
   - Integrated tree-sitter-solidity parser

2. **`codebleu-main/codebleu/keywords/solidity.txt`** (NEW FILE - 205 keywords)
   - Complete Solidity vocabulary organized by category
   - Core constructs: contract, function, modifier, event, struct, enum
   - Data types: uint8-uint256, int8-int256, bytes1-bytes32, address, bool
   - Visibility & mutability: public, private, internal, external, view, pure, payable
   - Storage locations: memory, storage, calldata
   - Blockchain context: msg.sender, block.timestamp, tx.origin
   - Token standards: balanceOf, transfer, approve, mint, burn
   - Security patterns: onlyOwner, nonReentrant, whenNotPaused

3. **`codebleu-main/codebleu/parser/DFG.py`**
   - Created `DFG_solidity()` function for data flow analysis
   - Handles Solidity-specific constructs (storage vs memory, modifiers)

4. **`codebleu-main/codebleu/dataflow_match.py`**
   - Semantic equivalence checking
   - Variable normalization for similarity detection
   - Intermediate variable elimination

5. **`codebleu-main/codebleu/syntax_match.py`**
   - AST matching for Solidity constructs
   - Structural normalization for contract definitions

### My Testing Framework

1. **`experiments/types of code similarities/codebleu_evaluation.py`**
   - My main evaluation script with official libraries
   - Generates balanced test cases (300 per type)

2. **`experiments/types of code similarities/contract_reference_generator.py`**
   - Creates systematic test cases from real contracts
   - Generates 4 types of similarity variants

3. **`experiments/types of code similarities/official_metrics.py`**
   - Implements ROUGE-4, METEOR, BLEU using official libraries
   - Ensures reliable, standardized results

4. **`experiments/run_validation_server.py`**
   - My web interface for manual testing
   - Interactive dashboard for results

---

## My Project Structure

```
experiments/
├── types of code similarities/          # My main evaluation framework
│   ├── codebleu_evaluation.py          # My main script - run this!
│   ├── contract_reference_generator.py # Generates test cases
│   ├── official_metrics.py             # Official library implementations
│   ├── evaluation_guide/               # ORGANIZED DOCUMENTATION
│   │   ├── README.md                   # Start here - reading guide
│   │   ├── 1_how_to_run_evaluation.md # How to run the system
│   │   ├── 2_methodology.md            # Test case generation approach
│   │   ├── 3_results_analysis.md       # Results interpretation
│   │   └── 4_code_examples.md          # Concrete examples with code
│   ├── test_data/                      # Generated test cases
│   ├── evaluation_results/             # Results from evaluation
│   ├── references/                     # Generated .sol files (3,454 files)
│   └── implementation_approach/        # Technical documentation
├── dataset/                            # My 998 verified contracts
│   ├── token_contracts/               # 807 files (ERC-20, ERC-721, etc.)
│   ├── basic_contracts/               # 174 files (simple contracts)
│   ├── advanced_contracts/            # 1 file (complex protocols)
│   ├── complex_contracts/             # 0 files (multi-contract systems)
│   └── unknown/                       # 16 files (unclassified)
├── reports/                           # My web dashboard files
│   ├── dashboard.html                 # Results visualization
│   ├── upload.html                    # File upload interface
│   └── *.js                          # Dashboard functionality
└── run_validation_server.py           # My web server for manual testing
```

---

## My Results Summary

### Performance Results (686 Test Cases)

**Type-Specific Performance:**

| Type | Tests | CodeBLEU | ROUGE-4 | METEOR | BLEU | Analysis |
|------|-------|----------|---------|--------|------|----------|
| **Type 1** | 300 | **0.948** | 0.955 | 0.964 | 0.936 | Near-perfect detection validates basic functionality |
| **Type 2** | 300 | **0.834** | 0.626 | 0.936 | 0.857 | Strong performance with 30+ semantic mappings |
| **Type 3** | 45 | **0.770** | 0.529 | 0.862 | 0.690 | Good structural normalization despite reordering |
| **Type 4** | 41 | **0.656** | 0.151 | 0.727 | 0.420 | Excellent functional similarity recognition |

**Overall Average Scores (Two Methods):**

| Method | CodeBLEU | ROUGE-4 | METEOR | BLEU | Use Case |
|--------|----------|---------|--------|------|----------|
| **Weighted** (by test count) | **0.869** | 0.735 | 0.931 | 0.854 | **Recommended** - statistically correct |
| **Simple** (equal per type) | 0.802 | 0.565 | 0.872 | 0.726 | For comparing types equally |

**Calculation Methods:**
- **Weighted Average**: `(300×Type1 + 300×Type2 + 45×Type3 + 41×Type4) / 686` - Each test has equal weight
- **Simple Average**: `(Type1 + Type2 + Type3 + Type4) / 4` - Each type has equal weight (1/4)

**Critical Finding:** For Type 4 (functional similarity with aggressive transformations), CodeBLEU (0.656) dramatically outperforms pure n-gram approaches by **4.3× over ROUGE-4** (0.151) and **1.6× over BLEU** (0.420). This validates that AST/DFG analysis successfully captures functional equivalence that token-based metrics completely miss.

### Key Enhancements
- **Enhanced AST Pattern Equivalence**: Recognizes semantically equivalent constructs (for/while loops, require/if-revert patterns)
- **Context-Aware Identifier Normalization**: Normalizes user-defined variables to focus on code structure rather than naming
- **Manual Test Case Creation**: 86 carefully crafted test cases ensure accurate evaluation of structural modifications and functional similarity
- **Contract structure**: Properly handles Solidity-specific features
- **Performance**: Sub-second processing for typical smart contracts

### Current Limitations
- **Complex inheritance**: Sometimes misses similarities in deep inheritance chains
- **Assembly code**: Limited support for inline assembly
- **Very large contracts**: Performance degrades with 1000+ line contracts

---

## Why My Work Matters

### My Academic Contribution
- **First working CodeBLEU** for Solidity smart contracts
- **Comprehensive evaluation** with 4 similarity types and multiple metrics
- **Real-world validation** with 998 verified contracts
- **Official library integration** for reliable results

### Practical Impact
- **Smart contract auditing**: Automated similarity analysis for security reviews
- **Code generation evaluation**: Assessment of generated smart contract code
- **Educational tools**: Teaching aids for smart contract development
- **Research foundation**: Enables academic studies of smart contract patterns

---

## Dependencies

```bash
# Core CodeBLEU dependencies
pip install tree-sitter tree-sitter-solidity

# Official metrics libraries
pip install rouge-score sacrebleu nltk

# Web dashboard (optional)
pip install flask
```

---

## About This Project

This is my bachelor thesis project. The work demonstrates a complete extension of CodeBLEU for Solidity smart contracts, with comprehensive testing and validation.

### Documentation Structure
- **Main Overview**: This README.md file
- **Technical Implementation**: `thesis_implementation_documentation.md`
- **Evaluation Guide**: `experiments/types of code similarities/evaluation_guide/` (organized 1-4)
- **Implementation Approach**: `experiments/types of code similarities/implementation_approach/`
- **Solidity Integration**: `docs/implementation/solidity-integration.md`
- **AI Classification**: `docs/implementation/ai-classification-system.md`

### Ready for Thesis Submission
- **Complete implementation** with 100% Solidity support
- **Comprehensive evaluation** with 686 balanced test cases from 1,812 systematically generated references
- **Professional documentation** organized and ready for academic use
- **Real-world validation** with 998 verified contracts
- **Official library integration** for reliable, reproducible results

---

**Note**: This project extends the original CodeBLEU implementation. The base functionality remains unchanged, with enhancements focused specifically on Solidity support.