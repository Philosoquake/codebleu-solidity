# CodeBLEU Extension for Solidity Smart Contracts
## Bachelor Thesis Project

**Author**: Klevi Elezi  
**Date**: October 2025  
**University**: TUHH - Bachelor Thesis - Data Engineering

---

## Overview

This project extends Microsoft's CodeBLEU metric to work with Solidity smart contracts. The original CodeBLEU does not support Solidity and fails when processing smart contract code. This extension provides full Solidity functionality.

### Problem Statement

Original CodeBLEU with Solidity contracts:
- **Complete failure**: CodeBLEU only supports Python, Java, C#, etc.
- **No Solidity parser**: Cannot understand Solidity syntax
- **Immediate crashes**: "Unsupported language" errors

After extension: Fully functional for Solidity contracts.

---

## Implementation

### Core Achievement
- **Before**: 0% Solidity support (complete failure)
- **After**: 100% Solidity support (fully functional)
- **Result**: Working CodeBLEU implementation for Solidity

### Four Types of Code Similarity Testing

Four distinct similarity types test the metric comprehensively:

1. **Type 1 (Exact Match - 846 cases)**: Same code, only comments and whitespace differ
   - Tests: Basic functionality - recognizing identical code
   - Actual: CodeBLEU 0.951, ROUGE-4 0.951, METEOR 0.963, BLEU 0.929

2. **Type 2 (Variable Renaming - 846 cases)**: Same logic, variables renamed
   - Tests: Dataflow analysis - semantic normalization
   - Actual: CodeBLEU 0.830, ROUGE-4 0.633, METEOR 0.939, BLEU 0.861

3. **Type 3 (Structural Modifications - 45 manual cases)**: Minimal structural changes preserving logic
   - Tests: Structural normalization
   - Manual extraction: 15-25 line functions from real contracts
   - Transformations: Reorder 2-3 statements, extract 1-2 intermediate variables
   - Actual: CodeBLEU 0.770, ROUGE-4 0.529, METEOR 0.862, BLEU 0.690

4. **Type 4 (Functional Similarity - 41 manual cases)**: Same functionality, different implementation
   - Tests: AST/DFG analysis for functional equivalence
   - Manual extraction: 15-25 line functions from real contracts
   - Transformations: Rename all variables, change loop styles, expand operators, add intermediates
   - Actual: CodeBLEU 0.656, ROUGE-4 0.151, METEOR 0.727, BLEU 0.420

### Additional Metrics Implemented
Three additional evaluation metrics using official libraries:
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
- **Total generated**: 1,778 test cases covering all similarity types
- **Total evaluated**: 686 test cases (balanced sampling)
  - Type 1: 300 evaluated from 846 automated cases
  - Type 2: 300 evaluated from 846 automated cases
  - Type 3: 45 evaluated (all manual cases)
  - Type 4: 41 evaluated (all manual cases)

**Additional Features:**
- **133 Solidity keywords** for weighted n-gram matching
- **482-line DFG_solidity function** for data flow analysis
- **Web dashboard** for interactive testing
- **Sub-second processing** for typical smart contracts

---

## Usage

### Quick Start
```bash
# Navigate to evaluation directory
cd experiments/types\ of\ code\ similarities

# Run evaluation
python codebleu_evaluation.py
```

Process:
1. Load test cases from test_data/evaluation_test_cases.json (1,778 pairs)
2. Run all 4 metrics (CodeBLEU, ROUGE-4, METEOR, BLEU)
3. Generate detailed results
4. Save to evaluation_results/

### Web Interface
```bash
# Start web server
cd experiments
python run_validation_server.py --server

# Access:
# http://localhost:8000/reports/dashboard.html
# http://localhost:8000/reports/upload.html
```

### Direct CodeBLEU Usage
```bash
# Install dependencies
pip install tree-sitter tree-sitter-solidity rouge-score sacrebleu nltk

# Use CodeBLEU with Solidity
python -m codebleu --lang solidity contract1.sol contract2.sol
```

### Documentation
Evaluation documentation in `experiments/types of code similarities/evaluation_guide/`:

1. How to run the evaluation
2. Methodology  
3. Results interpretation
4. Code examples

---

## Technical Changes

### Files Modified in CodeBLEU Core

1. **`codebleu-main/codebleu/utils.py`**
   - Added "solidity" to supported languages list
   - Integrated tree-sitter-solidity parser

2. **`codebleu-main/codebleu/keywords/solidity.txt`** (NEW FILE - 133 keywords)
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

### Testing Framework

1. **`experiments/types of code similarities/codebleu_evaluation.py`**
   - Main evaluation script with official libraries
   - Evaluates 686 balanced test cases

2. **`experiments/types of code similarities/contract_reference_generator.py`**
   - Generates systematic test cases from contracts
   - Creates Type 1/2 similarity variants

3. **`experiments/types of code similarities/official_metrics.py`**
   - Implements ROUGE-4, METEOR, BLEU using official libraries
   - Standardized results

4. **`experiments/run_validation_server.py`**
   - Web interface for testing
   - Interactive dashboard

---

## Project Structure

```
experiments/
├── types of code similarities/          # Evaluation framework
│   ├── codebleu_evaluation.py          # Main evaluation script
│   ├── contract_reference_generator.py # Generates test cases
│   ├── proper_reference_mapper.py      # Maps candidates to references
│   ├── official_metrics.py             # Official library implementations
│   ├── evaluation_guide/               # Documentation
│   │   ├── README.md                   # Reading guide
│   │   ├── 1_how_to_run_evaluation.md  # Execution instructions
│   │   ├── 2_methodology.md            # Methodology
│   │   ├── 3_results_analysis.md       # Results interpretation
│   │   └── 4_code_examples.md          # Code examples
│   ├── test_data/                      # Test case data
│   │   └── evaluation_test_cases.json  # 1,778 pairs
│   ├── evaluation_results/             # Evaluation results
│   ├── candidates/                     # Test candidates (2,694 files)
│   │   ├── type1/ (863 files)
│   │   ├── type2/ (863 files)
│   │   ├── type3/ (64 files)
│   │   └── type4/ (41 files)
│   └── implementation_approach/        # Technical docs
├── dataset/                            # 998 verified contracts
│   ├── token_contracts/                # 807 files
│   ├── basic_contracts/                # 174 files
│   ├── extracted_functions_type3/      # 46 files
│   ├── extracted_functions_type4/      # 41 files
│   ├── advanced_contracts/             # 1 file
│   └── unknown/                        # 16 files
├── reports/                            # Web dashboard
│   ├── dashboard.html
│   └── upload.html
└── run_validation_server.py            # Web server
```

---

## Results Summary

### Performance (686 Test Cases)

| Type | Tests | CodeBLEU | ROUGE-4 | METEOR | BLEU |
|------|-------|----------|---------|--------|------|
| **Type 1** | 300 | **0.951** | 0.951 | 0.963 | 0.929 |
| **Type 2** | 300 | **0.830** | 0.633 | 0.939 | 0.861 |
| **Type 3** | 45 | **0.770** | 0.529 | 0.862 | 0.690 |
| **Type 4** | 41 | **0.656** | 0.151 | 0.727 | 0.420 |

**Overall Scores:**

| Method | CodeBLEU | ROUGE-4 | METEOR | BLEU |
|--------|----------|---------|--------|------|
| **Weighted** | **0.869** | 0.736 | 0.932 | 0.853 |
| **Simple** | 0.802 | 0.566 | 0.873 | 0.725 |

**Calculation:**
- **Weighted**: `(300×Type1 + 300×Type2 + 45×Type3 + 41×Type4) / 686`
- **Simple**: `(Type1 + Type2 + Type3 + Type4) / 4`

### Key Features
- **Enhanced AST Pattern Equivalence**: Recognizes semantically equivalent constructs
- **Solidity-Specific DFG**: 482-line function for dataflow extraction
- **Manual Test Cases**: 86 carefully crafted cases for Types 3 & 4
- **Contract Structure**: Proper Solidity-specific handling
- **Performance**: Sub-second processing for typical contracts

### Limitations
- **Complex inheritance**: Deep inheritance chains may affect accuracy
- **Assembly code**: Limited inline assembly support
- **Large contracts**: Performance degrades with 1000+ lines

---

## Impact

### Academic Contribution
- Working CodeBLEU for Solidity smart contracts
- Comprehensive evaluation with 4 similarity types
- Real-world validation with 998 verified contracts
- Official library integration

### Practical Applications
- Smart contract auditing and security review
- Code generation evaluation
- Educational tools
- Research foundation for smart contract analysis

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

Bachelor thesis project extending CodeBLEU for Solidity smart contracts with comprehensive testing and validation.

### Documentation Structure
- **Main Overview**: README.md
- **Technical Implementation**: `thesis_implementation_documentation.md`
- **Evaluation Guide**: `experiments/types of code similarities/evaluation_guide/` (4 documents)
- **Implementation Approach**: `experiments/types of code similarities/implementation_approach/`
- **Solidity Integration**: `docs/implementation/solidity-integration.md`

### Status
- Complete implementation with 100% Solidity support
- Comprehensive evaluation with 686 balanced test cases from 1,778 pairs
- Professional documentation organized for academic use
- Real-world validation with 998 verified contracts
- Official library integration for reproducible results

---

**Note**: This project extends the original CodeBLEU implementation with Solidity-specific enhancements.