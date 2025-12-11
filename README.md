# CodeBLEU Extension for Solidity Smart Contracts
Originally authored by Klevi Elezi (TUHH, October 2025). The repository is maintained as an open resource for anyone who needs a Solidity-aware variant of CodeBLEU.

---

## Overview

This project extends Microsoft's CodeBLEU metric to work with Solidity smart contracts. The original CodeBLEU does not support Solidity and fails when processing smart-contract code; this extension adds the missing language support and releases the result as a general-purpose toolkit.

### Highlights

- Adds Solidity to the list of languages supported by CodeBLEU (tree-sitter based parsing, Solidity-specific keyword weighting, syntax and data-flow handling).
- Ships with a reproducible evaluation dataset and tooling so results can be regenerated or extended.
- Provides charts, documentation, and scripts that demonstrate how the extension behaves across clone types and against text-only baselines.

---

## Implementation

### Supported Clone Types
Four similarity regimes are covered in the evaluation suite:

1. **Type 1 (Exact Match - 846 cases)**: Same code, only comments and whitespace differ
   - Tests: Basic functionality - recognizing identical code
   - Actual: CodeBLEU 1.000, ROUGE-4 0.998, METEOR 0.998, BLEU 0.993

2. **Type 2 (Variable Renaming - 846 cases)**: Same logic, variables renamed
   - Tests: Dataflow analysis - semantic normalization
   - Actual: CodeBLEU 0.831, ROUGE-4 0.635, METEOR 0.939, BLEU 0.862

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

### Evaluation Dataset

- **Source:** 998 verified Solidity contracts from the DISL dataset (Hugging Face)
- **Composition:**
  - **998 verified Solidity contracts** from Hugging Face DISL dataset
    - Token contracts (ERC-20/721/1155): 807 files (80.9%)
    - Basic contracts: 174 files (17.4%)
    - Advanced contracts: 1 file (0.1%)
    - Unknown/edge cases: 16 files (1.6%)
  - Real-world code from production blockchain projects with diverse complexity

**Test Case Generation:**
- **Total generated**: 1,778 test cases covering all similarity types
- **Total evaluated**: 686 test cases (balanced sampling)
  - Type 1: 300 evaluated from 846 automated cases
  - Type 2: 300 evaluated from 846 automated cases
  - Type 3: 45 evaluated (all manual cases)
  - Type 4: 41 evaluated (all manual cases)

**Additional Capabilities:**
- 133 Solidity keywords curated for weighted n-gram matching
- Solidity-specific data-flow extractor (482 line implementation)
- Web dashboard (`experiments/run_validation_server.py`) for ad-hoc comparisons
- Typical evaluations run within seconds per code pair

---

## Usage

### Quick Start (CLI evaluation)
```bash
# Navigate to evaluation directory
cd experiments/types\ of\ code\ similarities

# Run evaluation
python codebleu_evaluation.py
```

Workflow:
1. Load test pairs from `test_data/evaluation_test_cases.json` (1,778 pairs).
2. Execute CodeBLEU, ROUGE-4, METEOR, and BLEU over a balanced subset (686 evaluations by default).
3. Results are written to `evaluation_results/` with full metric breakdowns.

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
The `experiments/types of code similarities/evaluation_guide/` folder contains:
1. Execution guide
2. Methodology notes
3. Results analysis
4. Worked examples

### Virtual Environment & Dependency Setup

- Create or reuse the bundled virtual environment before running any scripts:
  ```bash
  python -m venv venv        # only needed the first time
  source venv/bin/activate   # Windows: venv\Scripts\activate
  ```
  Reactivate this environment each time you open a new shell to avoid falling back to the system Python (which can trigger tree-sitter incompatibilities).
- With the environment active, install the consolidated dependency set:
  ```bash
  pip install -r requirements_solidity.txt
  ```
  The list includes the local CodeBLEU package (`-e ./codebleu-main`), tree-sitter parser stack, official metric libraries, Hugging Face `datasets`, and the shared `evaluate` dependency used across scripts such as `codebleu_evaluation.py`, `run_validation_server.py`, `download_contracts.py`, `official_metrics.py`, `classify_contracts.py`, and `proper_reference_mapper.py`.
- To verify everything is ready, run:
  ```bash
  python -c "import tree_sitter, tree_sitter_solid ity"
  python -m codebleu --help
  ```
  Both commands should complete without raising import errors.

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
   - Created `DFG_solidity()` function (482 lines)
   - Tracks data flow within functions (intra-procedural)
   - Handles variable dependencies and commutative operations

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

| Type | Description | Tests | CodeBLEU | ROUGE-4 | METEOR | BLEU |
|------|-------------|-------|----------|---------|--------|------|
| Type 1 | Exact Match (Comments/Whitespace) | 300 | **1.000** | 0.998 | 0.998 | 0.993 |
| Type 2 | Variable Renaming | 300 | **0.831** | 0.635 | 0.939 | 0.862 |
| Type 3 | Structural Modifications (Manual) | 45 | **0.770** | 0.529 | 0.862 | 0.690 |
| Type 4 | Functional Similarity (Manual) | 41 | **0.656** | 0.151 | 0.727 | 0.420 |

**Overall Scores:**

| Method | CodeBLEU | ROUGE-4 | METEOR | BLEU |
|--------|----------|---------|--------|------|
| **Weighted** | **0.890** | 0.758 | 0.947 | 0.882 |
| **Simple** | 0.814 | 0.578 | 0.882 | 0.741 |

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
- **Inline assembly**: Limited coverage of Solidity assembly constructs
- **Very large contracts**: Performance degrades noticeably beyond ~1,000 LOC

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

- The recommended installation path is `pip install -r requirements_solidity.txt` inside an activated virtual environment. This pulls in the local CodeBLEU package, tree-sitter grammars, Hugging Face tooling, and official metric libraries in one step.
- For manual installs or custom version pinning, refer to `requirements_solidity.txt` as the source of truth; all dependencies used by CLI scripts, dataset utilities, the validation server, and reference mappers are enumerated there.

---

## About This Project

Bachelor thesis project extending CodeBLEU for Solidity smart contracts with comprehensive testing and validation.

### Documentation Index
- `README.md`: high-level overview and usage
- `thesis_implementation_documentation.md`: detailed technical design and rationale
- `experiments/types of code similarities/evaluation_guide/`: execution + methodology notes
- `experiments/types of code similarities/implementation_approach/`: details on official metrics integration
- `docs/implementation/solidity-integration.md`: parser integration walkthrough

### Current Status
- Solidity support integrated and validated across all components
- Evaluation scripts and datasets included for reproducibility
- Documentation preserved and updated for community use
- Compatible with tree-sitter 0.22–0.25 and `tree-sitter-solidity` 1.2.12
- Additional contributions and extensions are welcome

---

**Note**: This project extends the original CodeBLEU implementation with Solidity-specific enhancements.# codebleu-solidity
