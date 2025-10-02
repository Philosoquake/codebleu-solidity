# Experiments - CodeBLEU for Solidity

This directory contains all experimental scripts and tools for your Bachelor thesis: **"Extending CodeBLEU for Solidity Smart Contracts"**

---

## 🚀 **Quick Start - Complete Workflow**

### **Step 1: Download Contracts** 
```bash
python download_contracts.py
```
- Downloads 1000 unique Solidity contracts from Hugging Face DISL
- Saves to `dataset/` directory
- Skips duplicates automatically

### **Step 2: Classify Contracts** 
```bash
python classify_contracts.py
```
- Classifies all contracts by type (Basic/Token/Advanced/Complex)
- Organizes contracts into subdirectories
- Saves results to `classification_results_[timestamp].json`

### **Step 3: Run Validation & Testing**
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

### **Step 4: Official Similarity Analysis**
```bash
cd "types of code similarities"
python run_official_analysis.py
```
- Generates systematic variants for 998 verified contracts (3,452+ test cases)
- Uses official libraries: rouge-score, sacrebleu, nltk
- Runs CodeBLEU, ROUGE-4, METEOR, and BLEU metrics
- Saves comprehensive results to `similarity_results/`

---

## 📁 **Directory Structure**

```
experiments/
├── download_contracts.py            # Downloads 1000 contracts from Hugging Face DISL
├── classify_contracts.py            # Classifies and organizes contracts by type
├── run_validation_server.py         # Validation tests + web server (all 4 metrics)
├── classification_results_*.json    # Classification results (646KB)
├── README.md                        # This file - complete workflow guide
│
├── dataset/                          # Your 1000 Solidity contracts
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
├── reports/                          # Web interface files
│   ├── dashboard.html                # Results dashboard
│   └── upload.html                   # Upload interface
│
└── types of code similarities/       # Similarity analysis framework
    ├── run_official_analysis.py      # ⭐ MAIN ENTRY POINT for analysis
    ├── official_metrics.py           # Official libraries: rouge-score, sacrebleu, nltk
    ├── contract_variant_generator.py # Generates systematic variants
    ├── similarity_results/           # Analysis results (3,452+ tests)
    └── implementation_approach/      # Documentation
        └── IMPLEMENTATION_APPROACH.md
```

---

## 🎯 **Main Scripts Explained**

### **1. `download_contracts.py`**
- **Purpose**: Build your evaluation dataset
- **Input**: Hugging Face DISL dataset
- **Output**: 1000 unique `.sol` files in `dataset/`
- **Run once**: Unless you need more contracts

### **2. `classify_contracts.py`**
- **Purpose**: Organize contracts by complexity
- **Input**: Contracts in `dataset/`
- **Output**: Organized subdirectories + `classification_results_*.json`
- **Run once**: After downloading contracts

### **3. `run_validation_server.py`**
- **Purpose**: Main validation tool for thesis
- **Input**: `validation_dataset/` files (automated) OR manual uploads (web UI)
- **Output**: Results in `results/`, web interface at port 8000
- **Run often**: For testing and demonstrations

### **4. `types of code similarities/run_official_analysis.py`**
- **Purpose**: Comprehensive metric comparison with official libraries
- **Input**: Systematic variants generated from 998 verified contracts
- **Output**: Complete analysis with all 4 metrics (3,452+ test cases)
- **Run for thesis**: Final evaluation results with realistic scores

---

## 📊 **For Your Thesis**

### **Key Results:**
1. **Dataset**: 998 verified Solidity contracts from Hugging Face DISL
2. **Classification**: 80.9% tokens, 17.4% basic, 1.6% unknown, 0.1% advanced
3. **Test Variants**: 3,452 systematic variants from real contracts
   - Type 1 (Exact Match): 1,582 tests (comments/whitespace changes)
   - Type 2 (Variable Renaming): 1,056 tests (same structure, renamed variables)
   - Type 3 (Structural Changes): 164 tests (added/removed functions)
   - Type 4 (Functional Similarity): 650 tests (cross-category comparisons)
4. **Official Metrics**: All tests evaluated with official libraries
   - **CodeBLEU: 0.753** ⭐ (custom Solidity extension)
   - **ROUGE-4 F1: 0.709** ⭐ (rouge-score library)
   - **METEOR: 0.814** ⭐ (nltk library)
   - **BLEU: 0.766** ⭐ (sacrebleu library)
5. **Validation**: 19 predefined test pairs covering AST, DataFlow, Syntax

### **Main Workflow:**
```bash
# One-time setup (already done):
python download_contracts.py    # Get contracts
python classify_contracts.py    # Organize contracts

# For thesis work:
python run_validation_server.py --server              # Manual testing
python run_validation_server.py --run-validations     # Automated tests
cd "types of code similarities" && python run_official_analysis.py  # Full analysis
```

---

## 📖 **Documentation**

- **`README.md`** (this file) - Complete workflow guide
- **`types of code similarities/implementation_approach/IMPLEMENTATION_APPROACH.md`** - Complete guide to ROUGE/METEOR/BLEU implementation
- **`classification_results_[timestamp].json`** - Detailed classification results for all 1000 contracts

---

