# Experiments - CodeBLEU for Solidity

This directory contains experimental scripts and tools for the bachelor thesis: **"Extending CodeBLEU for Solidity Smart Contracts"**

---

## Complete Workflow

### Step 1: Download Contracts 
```bash
python download_contracts.py
```
- Downloads 1000 unique Solidity contracts from Hugging Face DISL
- Saves to `dataset/` directory
- Skips duplicates automatically

### Step 2: Classify Contracts 
```bash
python classify_contracts.py
```
- Classifies all contracts by type (Basic/Token/Advanced/Complex)
- Organizes contracts into subdirectories
- Saves results to `classification_results_[timestamp].json`

### Step 3: Run Validation & Testing
```bash
# Option A: Web server only (manual upload/compare)
python run_validation_server.py --server

# Option B: Automated tests + web server
python run_validation_server.py --server --run-validations
```
- Runs automated validation tests from `validation_dataset/`
- Starts web interface at http://localhost:8000/reports/dashboard.html
- Manual upload and comparison via web UI
- Results cached in `results/`

### Step 4: Evaluation 
```bash
cd "types of code similarities"
python codebleu_evaluation.py
```
- Uses 1,778 test cases: 846 Type 1, 846 Type 2, 45 Type 3, 41 Type 4
- Samples 300 from Types 1 & 2, uses all Type 3 & 4 cases (686 total tests)
- Uses official libraries: rouge-score, sacrebleu, nltk
- Runs CodeBLEU, ROUGE-4, METEOR, and BLEU metrics
- Output includes detailed results with component breakdowns
- See `evaluation_guide/1_how_to_run_evaluation.md` for detailed instructions

---

## Directory Structure

```
experiments/
├── download_contracts.py            # Downloads contracts from Hugging Face DISL
├── classify_contracts.py            # Classifies and organizes contracts by type
├── run_validation_server.py         # Validation tests + web server (all 4 metrics)
├── classification_data/
│   └── contract_classification_results.json    # Classification results
├── README.md                        # This file - workflow guide
│
├── dataset/                          # 998 Solidity contracts
│   ├── basic_contracts/              # Utility, factory, proxy (174 contracts)
│   ├── token_contracts/              # ERC-20/721/1155 (807 contracts)
│   ├── advanced_contracts/           # DeFi, AMM, lending (1 contract)
│   ├── complex_contracts/            # Governance, staking (0 contracts)
│   ├── unknown/                      # Unclassified (16 contracts)
│   ├── extracted_functions_type3/    # Type 3 reference functions (46 files)
│   ├── extracted_functions_type4/    # Type 4 reference functions (41 files)
│   └── section_3_tests/              # Predefined test pairs (19 files)
│
├── validation_dataset/               # Predefined test pairs (19 files)
│   ├── ast_*.sol                     # AST matching tests
│   ├── df_*.sol                      # DataFlow matching tests
│   ├── syntax_*.sol                  # Syntax matching tests
│   ├── dataflow_*.sol                # Complex dataflow tests
│   └── token_erc20*.sol              # Token contract tests
│
├── results/                          # Validation results (cached)
├── reports/                          # Web interface files
│   ├── dashboard.html                # Results dashboard
│   └── upload.html                   # Upload interface
│
└── types of code similarities/       # Similarity analysis framework
    ├── codebleu_evaluation.py              # Main evaluation script
    ├── contract_reference_generator.py     # Generates Type 1/2 candidates
    ├── proper_reference_mapper.py          # Maps candidates to references
    ├── official_metrics.py                 # Metrics implementation
    ├── evaluation_guide/                   # Documentation
    │   ├── README.md                       # Reading guide
    │   ├── 1_how_to_run_evaluation.md      # Execution instructions
    │   ├── 2_methodology.md                # Test case methodology
    │   ├── 3_results_analysis.md           # Results interpretation
    │   └── 4_code_examples.md              # Code examples
    ├── test_data/                          # Test case data
    │   ├── evaluation_test_cases.json      # All test pairs (1,778 pairs)
    │   └── manual_type3_type4.json         # Manual case metadata
    ├── evaluation_results/                 # Evaluation results
    │   ├── codebleu_evaluation_results_*.json  # CodeBLEU results
    │   └── section_3_tests_*.json          # Section 3 test results
    ├── candidates/                         # Test case candidates
    │   ├── type1/                          # Type 1 candidates (863 files)
    │   ├── type2/                          # Type 2 candidates (863 files)
    │   ├── type3/                          # Type 3 candidates (64 files)
    │   └── type4/                          # Type 4 candidates (41 files)
    └── implementation_approach/            # Implementation documentation
        └── implementation_approach.md
```

---

## Main Scripts

### 1. `download_contracts.py`
- **Purpose**: Download evaluation dataset
- **Input**: Hugging Face DISL dataset
- **Output**: 998 unique `.sol` files in `dataset/`
- **Usage**: Run once to build dataset

### 2. `classify_contracts.py`
- **Purpose**: Organize contracts by complexity
- **Input**: Contracts in `dataset/`
- **Output**: Organized subdirectories + `classification_results.json`
- **Usage**: Run once after downloading contracts

### 3. `run_validation_server.py`
- **Purpose**: Validation tool with web interface
- **Input**: `validation_dataset/` files OR manual uploads via web
- **Output**: Results in `results/`, web interface at port 8000
- **Usage**: For testing and demonstrations

### 4. `types of code similarities/codebleu_evaluation.py`
- **Purpose**: Main evaluation script
- **Input**: 1,778 test cases (846 Type 1, 846 Type 2, 45 Type 3, 41 Type 4)
- **Sampling**: 300 from Types 1 & 2, all Type 3 & 4 (686 total tests)
- **Output**: Results with all 4 metrics (CodeBLEU, ROUGE-4, METEOR, BLEU)
- **Usage**: Run to generate evaluation results

---

## Key Results

### Dataset
- 998 verified Solidity contracts from Hugging Face DISL
- Classification: 80.9% tokens, 17.4% basic, 1.6% unknown, 0.1% advanced

### Test Cases
- Type 1: 846 pairs (comment/whitespace modifications)
- Type 2: 846 pairs (variable renaming)
- Type 3: 45 pairs (structural modifications, manually created)
- Type 4: 41 pairs (functional similarity, manually created)
- Total: 1,778 test case pairs

### Evaluation Results (686 tests)
- **Type 1**: CodeBLEU 0.951, ROUGE-4 0.951, METEOR 0.963, BLEU 0.929
- **Type 2**: CodeBLEU 0.830, ROUGE-4 0.633, METEOR 0.939, BLEU 0.861
- **Type 3**: CodeBLEU 0.770, ROUGE-4 0.529, METEOR 0.862, BLEU 0.690
- **Type 4**: CodeBLEU 0.656, ROUGE-4 0.151, METEOR 0.727, BLEU 0.420
- **Overall**: CodeBLEU 0.869 (weighted average)

### Validation Tests
- 19 predefined test pairs (10 evaluated)
- Coverage: AST matching, DataFlow, Syntax

---

## Standard Workflow

```bash
# One-time setup:
python download_contracts.py              # Download contracts
python classify_contracts.py              # Organize by type

# Validation and testing:
python run_validation_server.py --server  # Web interface
cd "types of code similarities"
python codebleu_evaluation.py             # Run evaluation
```

---

## Documentation

- `README.md` (this file) - Workflow overview
- `types of code similarities/evaluation_guide/` - Detailed guides
- `types of code similarities/implementation_approach/` - Implementation details
- `classification_data/contract_classification_results.json` - Classification data

---

