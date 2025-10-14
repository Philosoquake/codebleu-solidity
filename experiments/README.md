# My Experiments - CodeBLEU for Solidity

This directory contains all experimental scripts and tools for my Bachelor thesis: **"Extending CodeBLEU for Solidity Smart Contracts"**

---

## My Complete Workflow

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

### Step 4: Thesis Evaluation 
```bash
cd "types of code similarities"
python codebleu_evaluation.py
```
- Uses 1,812 test cases: 863 automated (Types 1 & 2), 86 manual (Types 3 & 4)
- Samples 300 from Types 1 & 2, uses all available manual cases for Types 3 & 4
- Uses official libraries: rouge-score, sacrebleu, nltk
- Runs CodeBLEU, ROUGE-4, METEOR, and BLEU metrics
- **Thesis-ready output** with clear reference/candidate identification
- See `evaluation_guide/1_how_to_run_evaluation.md` for simple instructions

---

## My Directory Structure

```
experiments/
├── download_contracts.py            # Downloads 1000 contracts from Hugging Face DISL
├── classify_contracts.py            # Classifies and organizes contracts by type
├── run_validation_server.py         # Validation tests + web server (all 4 metrics)
├── classification_data/
│   └── contract_classification_results.json    # Classification results (646KB)
├── README.md                        # This file - complete workflow guide
│
├── dataset/                          # My 1000 Solidity contracts
│   ├── basic_contracts/              # Utility, factory, proxy (174 contracts)
│   ├── token_contracts/              # ERC-20/721/1155 (807 contracts)
│   ├── advanced_contracts/           # DeFi, AMM, lending (1 contract)
│   ├── complex_contracts/            # Governance, staking (0 contracts)
│   ├── unknown/                      # Unclassified (16 contracts)
│   └── section_3_tests/              # Special test files (2 contracts)
│
├── validation_dataset/               # Predefined test pairs (19 files)
│   ├── ast_hyp.sol, ast_ref.sol      # AST matching tests
│   ├── df_*.sol                      # DataFlow matching tests
│   ├── syntax_*.sol                  # Syntax matching tests
│   ├── dataflow_*.sol                # Complex dataflow tests
│   ├── token_erc20*.sol              # Token contract tests
│   └── test_basic_contract.sol       # Main test contract
│
├── results/                          # Validation results (cached)
├── reports/                          # My web interface files
│   ├── dashboard.html                # Results dashboard
│   └── upload.html                   # Upload interface
│
└── types of code similarities/       # My similarity analysis framework
    ├── codebleu_evaluation.py           #  MAIN ENTRY POINT for evaluation
    ├── contract_reference_generator.py  # Generates systematic references
    ├── official_metrics.py              # Official libraries implementation
    ├── evaluation_guide/                    # Organized documentation
    │   ├── README.md                        # Start here - reading guide
    │   ├── 1_how_to_run_evaluation.md       # How to run the system
    │   ├── 2_methodology.md                 # Test case generation approach
    │   ├── 3_results_analysis.md            # Results interpretation
    │   └── 4_code_examples.md               # Concrete examples with code
    ├── test_data/                       # Test case mappings
    │   ├── evaluation_test_cases.json   # All test case metadata
    │   └── manual_type3_type4.json      # Manual Type 3 & 4 cases
    ├── evaluation_results/              # Evaluation results
    │   └── codebleu_evaluation_results_*.json  # Detailed test results
    ├── candidates/                      # Test case candidates
    │   ├── type1/                       # Type 1 automated candidates
    │   ├── type2/                       # Type 2 automated candidates
    │   ├── type3/                       # Type 3 manual candidates
    │   └── type4/                       # Type 4 manual candidates
    └── implementation_approach/         # Documentation
        └── implementation_approach.md
```

---

## My Main Scripts Explained

### 1. `download_contracts.py`
- **Purpose**: Build my evaluation dataset
- **Input**: Hugging Face DISL dataset
- **Output**: 1000 unique `.sol` files in `dataset/`
- **Run once**: Unless I need more contracts

### 2. `classify_contracts.py`
- **Purpose**: Organize contracts by complexity
- **Input**: Contracts in `dataset/`
- **Output**: Organized subdirectories + `classification_results_*.json`
- **Run once**: After downloading contracts

### 3. `run_validation_server.py`
- **Purpose**: Main validation tool for my thesis
- **Input**: `validation_dataset/` files (automated) OR manual uploads (web UI)
- **Output**: Results in `results/`, web interface at port 8000
- **Run often**: For testing and demonstrations

### 4. `types of code similarities/codebleu_evaluation.py`
- **Purpose**: Comprehensive CodeBLEU evaluation with official libraries
- **Input**: 1,812 test cases (863 automated Types 1 & 2, 86 manual Types 3 & 4)
- **Sampling**: 300 from Types 1 & 2, all available manual cases for Types 3 & 4
- **Output**: Complete analysis with all 4 metrics
- **Evaluation format**: Clear reference/candidate identification, type numbers (1-4)
- **Run for evaluation**: Comprehensive results with realistic scores

---

## For My Research

### My Key Results:
1. **Dataset**: 998 verified Solidity contracts from Hugging Face DISL
2. **Classification**: 80.9% tokens, 17.4% basic, 1.6% unknown, 0.1% advanced
3. **Test Cases**: 
   - Type 1: 863 automated cases (comment/whitespace modifications)
   - Type 2: 863 automated cases (variable renaming with semantic mappings)
   - Type 3: 45 manual cases (minimal structural changes, 15-25 lines each)
   - Type 4: 41 manual cases (aggressive transformations, 15-25 lines each)
4. **Evaluation Results**: All 4 metrics on all types
   - **Type 1 - CodeBLEU: 0.948**, ROUGE-4: 0.955, METEOR: 0.964, BLEU: 0.936
   - **Type 2 - CodeBLEU: 0.834**, ROUGE-4: 0.626, METEOR: 0.936, BLEU: 0.857
   - **Type 3 - CodeBLEU: 0.770**, ROUGE-4: 0.529, METEOR: 0.807, BLEU: 0.690
   - **Type 4 - CodeBLEU: 0.656**, ROUGE-4: 0.151, METEOR: 0.727, BLEU: 0.420  
     (Critical: CodeBLEU outperforms pure n-grams by 4.3× for functional similarity!)
5. **Validation**: 19 predefined test pairs covering AST, DataFlow, Syntax

### My Main Workflow:
```bash
# One-time setup (already done):
python download_contracts.py    # Get contracts
python classify_contracts.py    # Organize contracts

# For research work:
python run_validation_server.py --server              # Manual testing
python run_validation_server.py --run-validations     # Automated tests
cd "types of code similarities" && python codebleu_evaluation.py  # CodeBLEU evaluation
```

---

## My Documentation

- **`README.md`** (this file) - Complete workflow guide
- **`types of code similarities/implementation_approach/implementation_approach.md`** - Complete guide to ROUGE/METEOR/BLEU implementation
- **`classification_data/contract_classification_results.json`** - Detailed classification results for all 1000 contracts

---

