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

1. **Type 1 (Exact Match)**: Same code, different comments/spacing → **93.2% average**
2. **Type 2 (Variable Renaming)**: Same logic, different variable names → **75.5% average**  
3. **Type 3 (Structural Changes)**: Same logic, reordered/removed/modified functions → **86.2% average**
4. **Type 4 (Functional Similarity)**: Different code, same functionality → **74.2% average**

### Additional Metrics I Implemented
I added three more evaluation metrics using official libraries:
- **ROUGE-4**: Using `rouge-score` library (Google's implementation)
- **METEOR**: Using `nltk.translate.meteor_score` (official NLTK)
- **BLEU**: Using `sacrebleu` library (standardized implementation)

### Real-World Testing
- **998 verified Solidity contracts** from Hugging Face DISL dataset
- **3,452 test cases generated**, with **1,200 cases evaluated** (300 per type, balanced sampling)
- **Web dashboard** for interactive testing and visualization
- **Performance**: <1 second per contract comparison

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
1. Load 3,452 pre-generated test cases from 998 verified contracts
2. Select balanced sample of 1,200 test cases (300 per similarity type)
3. Run all 4 metrics (CodeBLEU, ROUGE-4, METEOR, BLEU)
4. Show detailed results with clear reference/candidate identification
5. Save results for thesis documentation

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

2. **`codebleu-main/codebleu/keywords/solidity.txt`** (NEW FILE)
   - 206 Solidity-specific keywords covering complete vocabulary
   - Includes contract, function, modifier, event, storage, memory, etc.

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

### Overall Performance
- **CodeBLEU**: 0.823 average score
- **ROUGE-4 F1**: 0.772 average score  
- **METEOR**: 0.891 average score
- **BLEU**: 0.877 average score

### What Works Well
- **Exact match detection**: 93.2% average for identical contracts
- **Variable renaming**: 75.5% average despite different names
- **Structural changes**: 86.2% average with function reordering/removal/modification
- **Functional similarity**: 74.2% average with semantic-preserving transformations
- **Contract structure**: Properly handles Solidity-specific features
- **Performance**: Fast enough for practical use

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
- **Comprehensive evaluation** with 1,200 balanced test cases from 3,452 generated references
- **Professional documentation** organized and ready for academic use
- **Real-world validation** with 998 verified contracts
- **Official library integration** for reliable, reproducible results

---

**Note**: This project extends the original CodeBLEU implementation. The base functionality remains unchanged, with enhancements focused specifically on Solidity support.