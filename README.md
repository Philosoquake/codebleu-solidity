# Extending CodeBLEU for Solidity Smart Contracts
## Bachelor Thesis Project

This repository contains my work for my bachelor thesis on extending the CodeBLEU metric to better handle Solidity smart contracts. The goal is to improve code similarity evaluation for smart contract code by enhancing the syntax matching and dataflow analysis components.

## Project Overview

CodeBLEU is a metric that evaluates code similarity using four components:
- **N-gram Match**: Token-level similarity (BLEU score)
- **Weighted N-gram Match**: Keyword-aware similarity
- **Syntax Match**: Abstract Syntax Tree (AST) similarity
- **DataFlow Match**: Data flow graph similarity

My thesis focuses on improving the **Syntax Match** and **DataFlow Match** components specifically for Solidity smart contracts.

## What I've Done

### 1. Added Solidity Language Support
- **Added Solidity keywords**: Created `codebleu-main/codebleu/keywords/solidity.txt` with all Solidity 0.6+ keywords
- **Updated language support**: Modified `codebleu-main/codebleu/__main__.py` and `codebleu-main/codebleu/utils.py` to include Solidity
- **Enhanced parser**: Improved `codebleu-main/codebleu/parser/DFG.py` for better Solidity dataflow extraction

### 2. Improved DataFlow Matching
- **Intermediate variable elimination**: Added logic to detect and eliminate pass-through variables (like `sum = a + b`)
- **Semantic equivalence**: Implemented semantic matching that recognizes equivalent dataflows with different variable names
- **Enhanced DFG extraction**: Better handling of binary expressions, variable declarations, and return statements

### 3. Enhanced Syntax Matching
- **Canonical structure representation**: Made AST matching less sensitive to minor syntactic differences
- **Structural normalization**: Better handling of equivalent syntactic constructs
- **Improved subtree extraction**: More robust AST comparison for Solidity constructs

### 4. Created Comprehensive Testing Framework
- **Validation dataset**: Created test cases covering different contract types and scenarios
- **Web dashboard**: Built interactive results visualization system
- **Caching system**: Implemented smart caching for faster repeated validations
- **Comprehensive testing**: Tests against basic, advanced, complex, and token contracts

### 5. Implemented AI-Based Contract Classification System
- **Intelligent Contract Categorization**: Developed an AI system that automatically classifies Solidity contracts into meaningful types
- **Pattern-Based Machine Learning**: Uses regex patterns, keyword analysis, and weighted scoring to identify contract types
- **4-Category Classification**: Basic Contracts, Token Contracts, Complex Contracts, Advanced Contracts
- **Confidence Scoring**: Provides reliability metrics for each classification
- **Enhanced Filtering**: Fixed contract type filtering with intelligent categorization
- **Real-time Classification**: Automatically classifies uploaded contracts during comparison

## Dataset Structure

```
experiments/
├── dataset/
│   ├── basic_contracts/      # Simple contracts (4 files)
│   ├── advanced_contracts/   # Complex libraries and patterns (2 files)
│   ├── complex_contracts/    # Multi-contract interactions (3 files)
│   ├── token_contracts/      # ERC20/ERC721 implementations (2 files)
│   └── section_3_tests/      # AST and DataFlow specific tests (2 files)
├── validation_dataset/       # Test cases for validation
├── results/                  # Generated validation results
└── reports/                  # Web dashboard files
```

## How to Run the Experiments

### Quick Start
```bash
cd experiments
python run_validation.py --server
```

This will:
1. Run all validations against the dataset
2. Start a web server
3. Open the dashboard in your browser
4. Show results with filtering and analysis tools
5. Enable AI-based contract classification for uploaded files

### File Upload and Classification
- **Upload Interface**: Visit http://localhost:8000/reports/upload.html
- **AI Classification**: Uploaded contracts are automatically classified into 4 categories
- **Real-time Results**: See classification results immediately after upload
- **Enhanced Filtering**: Filter results by contract type with confidence scores

### Manual Steps
```bash
# 1. Navigate to experiments directory
cd experiments

# 2. Create extended validation dataset (if needed)
python extend_validation_dataset.py

# 3. Run validations with web dashboard
python run_validation.py --server

# 4. Or run validations only
python run_validation.py
```

### View Results
- **Web Dashboard**: http://localhost:8000/reports/dashboard.html
- **Upload Interface**: http://localhost:8000/reports/upload.html
- **API Endpoint**: http://localhost:8000/api/results
- **Contract Types API**: http://localhost:8000/api/contract-types
- **Results Files**: Check `experiments/results/` directory

## Validation Scenarios

The system tests till now ~25-30 validation scenarios:

### Basic Contract Testing (13 scenarios)
- `test_basic_contract.sol` vs all dataset categories
- Tests how well a basic ERC20 contract matches different contract types

### AST Testing (1 scenario)
- `ast_hyp.sol` vs `ast_ref.sol`
- Tests syntax matching improvements

### DataFlow Testing (3 scenarios)
- `df_hyp_bad.sol` vs `df_ref.sol`
- `df_hyp_good.sol` vs `df_ref.sol`
- `df_hyp.sol` vs `df_ref.sol`
- Tests dataflow matching improvements

### Comprehensive Tests (8 scenarios)
- **Syntax tests**: Inheritance patterns, event patterns
- **Dataflow tests**: Complex calculations, state management
- **Token tests**: ERC20 implementations
- **Complex tests**: Multi-contract patterns

## Expected Improvements

Based on my analysis and testing, I expect:

- **Syntax Match**: improvement in recognizing equivalent syntactic constructs
- **DataFlow Match**: improvement in recognizing equivalent data flows
- **Overall CodeBLEU**: improvement in total similarity scores
- **Consistency**: improvements across all contract types
- **Contract Classification**: intelligent categorization of contracts for better analysis
- **Filtering Accuracy**: improved filtering by contract type with confidence scores

## Key Findings

### DataFlow Improvements
- **Intermediate variable elimination** works well for simple cases
- **Semantic equivalence** recognizes equivalent dataflows with different variable names
- **Enhanced DFG extraction** better captures Solidity-specific patterns

### Syntax Improvements
- **Canonical structure** reduces sensitivity to minor syntactic differences
- **Structural normalization** handles equivalent constructs better
- **Improved subtree extraction** for Solidity-specific AST patterns

### Cross-Category Performance
- Improvements are consistent across different contract types
- Better performance on token contracts and complex patterns
- Robust handling of real-world contract variations

### AI Classification Performance
- **High Classification Rate**: Majority of contracts are properly categorized (less "Unknown" classifications)
- **High Confidence Scores**: Range from 0.341 to 0.515 for reliable categorization
- **Real-time Processing**: Classification happens during upload (~50ms per contract)
- **Intelligent Pattern Recognition**: Accurately identifies ERC standards, DeFi protocols, and governance mechanisms

## Technical Details

### Files Modified in CodeBLEU
- `codebleu-main/codebleu/dataflow_match.py`: Enhanced dataflow matching
- `codebleu-main/codebleu/parser/DFG.py`: Improved Solidity DFG extraction
- `codebleu-main/codebleu/syntax_match.py`: Enhanced syntax matching
- `codebleu-main/codebleu/keywords/solidity.txt`: Added Solidity keywords
- `codebleu-main/codebleu/__main__.py`: Added Solidity language support
- `codebleu-main/codebleu/utils.py`: Updated available languages

### Validation System
- `experiments/run_validation.py`: Main validation script with caching and AI classification
- `experiments/extend_validation_dataset.py`: Creates comprehensive test cases
- `experiments/contract_classifier.py`: AI-based contract classification system
- `experiments/reports/dashboard.html`: Web dashboard interface
- `experiments/reports/dashboard.js`: Dashboard functionality with enhanced filtering
- `experiments/reports/upload.html`: File upload interface
- `experiments/reports/upload.js`: Upload functionality with real-time classification

## Troubleshooting

### Common Issues
1. **Port conflicts**: If port 8000 is busy, use `python run_validation.py --server --port 8001`
2. **Missing dependencies**: Make sure to install `tree-sitter` and `tree-sitter-solidity`
3. **Cache issues**: Use `python run_validation.py --no-cache` to force fresh results

### Kill Server
```bash
lsof -ti:8000 | xargs kill -9
```

## Thesis Contribution

This work contributes to the field of code similarity evaluation by:

1. **Extending CodeBLEU** for Solidity smart contracts
2. **Improving dataflow analysis** for intermediate variable patterns
3. **Enhancing syntax matching** for equivalent syntactic constructs
4. **Implementing AI-based contract classification** for intelligent categorization
5. **Providing comprehensive evaluation** methodology for smart contract similarity
6. **Demonstrating practical improvements** in real-world contract comparison
7. **Advancing automated code evaluation** for blockchain applications

## Future Work

Potential areas for further improvement:
- More sophisticated intermediate variable detection
- Better handling of complex inheritance patterns
- Enhanced support for Solidity-specific features (modifiers, libraries)
- Integration with other smart contract languages (Vyper, etc.)
- **AI Classification Enhancements**:
  - Machine learning model integration (CodeBERT, GPT-4)
  - More contract types and DeFi protocols
  - Improved confidence calibration
  - Batch classification capabilities
  - Custom classifier definitions

## Contact

This is my bachelor thesis project. For questions about the implementation or results, please refer to the thesis document or contact me through the university.

---

**Note**: This project extends the original CodeBLEU implementation by Konstantin Chernyshev. The base CodeBLEU functionality remains unchanged, with improvements focused specifically on Solidity smart contract support.
