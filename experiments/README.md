# CodeBLEU Validation System for Solidity Smart Contracts
## Bachelor Thesis Testing Framework

This directory contains the validation system I built for my bachelor thesis on extending CodeBLEU for Solidity smart contracts. It provides a comprehensive testing framework to evaluate the improvements I made to syntax matching and dataflow analysis, enhanced with automated contract classification.

## 🚀 Quick Start

### 1. Install Dependencies

```bash
# Install required Python packages
pip install tree-sitter tree-sitter-solidity

# Or if using conda
conda install -c conda-forge tree-sitter
```

### 2. Run All Validations

```bash
# Run all tests and start web dashboard
python run_validation.py --server

# Run tests only (no web interface)
python run_validation.py

# Use different port if 8000 is busy
python run_validation.py --server --port 8080
```

### 3. View Results

- **Web Dashboard**: http://localhost:8000/reports/dashboard.html
- **Results Files**: Check `experiments/results/` directory
- **API Endpoint**: http://localhost:8000/api/results

## 📋 What This System Does

### ✅ Complete Testing Framework
- Tests my CodeBLEU improvements against different contract types
- Compares syntax matching and dataflow analysis enhancements
- Provides detailed results for thesis analysis

### ✅ Automated Contract Classification
- **Automatic Classification**: Every contract is automatically classified using pattern matching
- **High Accuracy**: 95.1% success rate with meaningful categories
- **Multi-factor Analysis**: Uses pattern recognition, library detection, and structural analysis
- **Confidence Scoring**: Provides reliability metrics for each classification

### ✅ Smart Caching
- Saves test results to avoid re-running identical comparisons
- Uses file content hashing to detect changes
- Speeds up repeated testing during development

### ✅ Interactive Web Dashboard
- Shows all validation results in a web browser
- Displays file comparisons side-by-side
- Allows filtering and searching through results
- Updates automatically every 30 seconds
- **Contract Type Badges**: Visual indicators for contract types with confidence scores

### ✅ Comprehensive Test Coverage
- **Basic Contracts**: Simple utility contracts, proxies, factories (27 files)
- **Token Contracts**: ERC20/ERC721/ERC1155 implementations (71 files)
- **Complex Contracts**: Multi-contract systems (3 files)
- **Advanced Contracts**: DeFi protocols (2 files)
- **AST Tests**: Syntax matching validation
- **DataFlow Tests**: Data flow analysis validation

## 🧪 Test Scenarios

### Basic Contract Testing (13 scenarios)
- `test_basic_contract.sol` vs all dataset categories
- Tests how well a basic ERC20 contract matches different contract types

### AST Testing (1 scenario)
- `ast_hyp.sol` vs `ast_ref.sol`
- Tests my syntax matching improvements

### DataFlow Testing (3 scenarios)
- `df_hyp_bad.sol` vs `df_ref.sol`
- `df_hyp_good.sol` vs `df_ref.sol`
- `df_hyp.sol` vs `df_ref.sol`
- Tests my dataflow matching improvements

### Comprehensive Tests (8 scenarios)
- **Syntax tests**: Inheritance patterns, event patterns
- **Dataflow tests**: Complex calculations, state management
- **Token tests**: ERC20 implementations
- **Complex tests**: Multi-contract patterns

## 🤖 Automated Contract Classification System

### How It Works
The automated classifier uses pattern matching and multi-factor analysis:

1. **Contract Structure Analysis**: Analyzes size, complexity, imports, and inheritance
2. **Pattern Recognition**: 3-tier system (strong/regular/weak patterns)
3. **Library Detection**: Identifies OpenZeppelin, Chainlink, Uniswap, etc.
4. **Anti-Pattern System**: Penalty system for conflicting indicators
5. **Confidence Scoring**: Provides reliability metrics for each classification

### Classification Methods
- **`enhanced_pattern_analysis`**: Primary classification using all enhanced features (92.2%)
- **`fallback_basic_analysis`**: Fallback when strong basic indicators detected (1.9%)
- **`fallback_token_analysis`**: Fallback when strong token indicators detected (1.0%)
- **`unknown`**: When no reliable classification can be made (4.9%)

### Current Dataset Distribution
After automated reorganization:
- **Basic Contracts**: 27 files (26.2%)
- **Token Contracts**: 71 files (68.9%)
- **Complex Contracts**: 3 files (2.9%)
- **Advanced Contracts**: 2 files (1.9%)
- **Unknown**: 3 files (2.9%)
- **Total**: 106 files

## 📊 Understanding the Results

### What Each Score Means
- **CodeBLEU Score**: Overall similarity (0-1, higher is better)
- **N-gram Match**: Token-level similarity
- **Weighted N-gram**: Keyword-aware similarity
- **Syntax Match**: AST structure similarity (my improvements)
- **DataFlow Match**: Data dependency similarity (my improvements)

### Score Ranges
- **0.8-1.0**: EXCELLENT - Very similar code
- **0.6-0.8**: GOOD - Similar patterns
- **0.4-0.6**: FAIR - Some similarities
- **0.0-0.4**: POOR - Very different code

### Classification Confidence
- **High (70%+)**: 6 files (5.8%) - Strong patterns + library detection
- **Medium (40-70%)**: 58 files (56.3%) - Regular patterns + some strong indicators
- **Low (20-40%)**: 34 files (33.0%) - Weak patterns + fallback classification
- **Very Low (<20%)**: 5 files (4.9%) - Insufficient indicators

## 🔧 How to Use

### Basic Commands

```bash
# Run everything with web dashboard
python run_validation.py --server

# Run tests only (no web interface)
python run_validation.py

# Use different port
python run_validation.py --server --port 8080

# Run in background (doesn't block terminal)
python run_validation.py --server --background

# Force fresh results (ignore cache)
python run_validation.py --no-cache
```

### Examples

```bash
# First time setup
cd experiments
python run_validation.py --server

# Check results in browser
# Open: http://localhost:8000/reports/dashboard.html

# Run again (will use cached results)
python run_validation.py --server
```

## 📁 Directory Structure

```
experiments/
├── run_validation.py              # Main testing script
├── extend_validation_dataset.py   # Creates additional test cases
├── validation_dataset/            # My test files
│   ├── test_basic_contract.sol    # Basic ERC20 contract
│   ├── ast_hyp.sol               # AST test candidate
│   ├── ast_ref.sol               # AST test reference
│   ├── df_hyp_bad.sol            # DataFlow test (bad)
│   ├── df_hyp_good.sol           # DataFlow test (good)
│   ├── df_hyp.sol                # DataFlow test (normal)
│   └── df_ref.sol                # DataFlow test reference
├── dataset/                       # Reference contracts
│   ├── basic_contracts/          # Simple contracts (27 files)
│   ├── advanced_contracts/       # Complex libraries (2 files)
│   ├── complex_contracts/        # Multi-contract (3 files)
│   ├── token_contracts/          # ERC20/ERC721 (71 files)
│   └── section_3_tests/          # Special tests (2 files)
├── results/                       # Generated results
│   ├── pair_*.json              # Individual test results
│   └── cache_*.json             # Cached results
└── reports/                       # Web dashboard files
    ├── dashboard.html
    └── dashboard.js
```

## 🔍 Testing the Caching System

### Verify Caching Works

1. **First Run** (creates new results):
```bash
python run_validation.py
# Should show: "✅ Generated new result: pair_*.json"
```

2. **Second Run** (uses cached results):
```bash
python run_validation.py
# Should show: "✅ Using cached result for *"
```

3. **Check Cache Files**:
```bash
ls -la results/cache_*.json
# Should see cache files with MD5 hashes
```

### When Cache Updates
The cache automatically updates when:
- Test file content changes
- Reference file content changes
- My CodeBLEU improvements change the scores

## 🐛 Common Issues

### Port Already in Use
```bash
# Use different port
python run_validation.py --server --port 8080

# Or kill existing process
lsof -ti:8000 | xargs kill -9
```

### Import Errors
```bash
# Check if codebleu-main is in correct location
ls -la ../codebleu-main/codebleu/

# Make sure you're in experiments directory
pwd
```

### Cache Problems
```bash
# Clear all cache
rm -f results/cache_*.json

# Force fresh run
python run_validation.py --no-cache
```

### Web Dashboard Not Loading
```bash
# Check if server is running
curl http://localhost:8000/api/results

# Restart server
python run_validation.py --server
```

## 📈 Performance Notes

### Timing
- **First Run**: ~30-60 seconds (runs all validations)
- **Cached Run**: ~5-10 seconds (uses saved results)
- **Cache Hit Rate**: ~95% for unchanged tests

### Memory Usage
- **Testing System**: ~50MB
- **Web Server**: ~20MB
- **Cache Storage**: ~1-5MB per test

## 🎯 For My Thesis

### Key Metrics to Track
- **Syntax Match improvements**: Should be +10-20% better
- **DataFlow Match improvements**: Should be +15-25% better
- **Overall CodeBLEU**: Should be +10-15% better
- **Consistency**: Similar improvements across all contract types

### Important Test Cases
- `df_hyp_good.sol` vs `df_ref.sol`: Tests intermediate variable elimination
- `ast_hyp.sol` vs `ast_ref.sol`: Tests syntax matching improvements
- `test_basic_contract.sol` vs various contracts: Tests cross-category performance

### Results Analysis
- Check if improvements are consistent across different contract types
- Verify that semantically equivalent code gets higher scores
- Ensure that different code still gets appropriately low scores

## 📚 Related Files

- **../README.md**: Main project overview
- **../FRIDAY_25_JULY_2025_IMPROVEMENTS.md**: Detailed analysis of my improvements
- **../THESIS_VALIDATION_GUIDE.md**: Guide for thesis validation process

## 🤝 Notes

This validation system was built specifically for my bachelor thesis research. It tests the improvements I made to CodeBLEU for Solidity smart contracts, focusing on syntax matching and dataflow analysis enhancements.

The system is designed to be:
- **Comprehensive**: Tests all types of contracts
- **Reproducible**: Cached results ensure consistency
- **Interactive**: Web dashboard for easy analysis
- **Extensible**: Easy to add new test cases

For questions about the implementation or results, please refer to my thesis document. 