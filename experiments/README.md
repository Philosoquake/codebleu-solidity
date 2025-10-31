# Experiments - CodeBLEU for Solidity

This directory contains the tooling used to reproduce the evaluation of the Solidity-aware CodeBLEU extension: dataset preparation, classification, validation, and metric benchmarking.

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
- Uses 1,778 generated test cases: 846 Type 1, 846 Type 2, 45 Type 3, 41 Type 4
- Evaluates 686 pairs by default (300 sampled from Type 1/2, all Type 3/4)
- Invokes CodeBLEU plus ROUGE-4, METEOR, and BLEU via official libraries
- Produces JSON summaries with component breakdowns in `evaluation_results/`
- See `evaluation_guide/1_how_to_run_evaluation.md` for step-by-step details

---

## Directory Structure

```
experiments/
├── download_contracts.py            # Downloads contracts from Hugging Face DISL
├── classify_contracts.py            # Classifies and organizes contracts by type
├── run_validation_server.py         # Validation tests + web server (CodeBLEU + optional metrics)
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

## Key Facts

**Dataset Summary**
- 998 verified Solidity contracts gathered from the DISL dataset
- Distribution: 80.9 % token contracts, 17.4 % basic, 1.6 % unknown, 0.1 % advanced

**Generated Test Pairs**
- Type 1 (comments/whitespace): 846
- Type 2 (identifier renaming): 846
- Type 3 (structural edits, curated): 45
- Type 4 (functional similarity, curated): 41
- Total: 1,778

**Evaluation Results (686 measured pairs, equal weights 0.25)**
- Type 1: CodeBLEU 1.000, ROUGE-4 0.998, METEOR 0.998, BLEU 0.993
- Type 2: CodeBLEU 0.831, ROUGE-4 0.635, METEOR 0.939, BLEU 0.862
- Type 3: CodeBLEU 0.770, ROUGE-4 0.529, METEOR 0.862, BLEU 0.690
- Type 4: CodeBLEU 0.656, ROUGE-4 0.151, METEOR 0.727, BLEU 0.420
- Weighted averages: CodeBLEU 0.890, ROUGE-4 0.758, METEOR 0.947, BLEU 0.882

**Validation Dataset**
- 19 predefined comparisons covering AST, data-flow, syntax, and token scenarios
- Accessible via `run_validation_server.py` or by inspecting the JSON outputs in `results/`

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

- `README.md` (this file): workflow overview
- `types of code similarities/evaluation_guide/`: detailed guides
- `types of code similarities/implementation_approach/`: implementation details
- `classification_data/contract_classification_results.json`: contract classification output

---

