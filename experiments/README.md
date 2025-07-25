# CodeBLEU Validation System

A unified validation system for CodeBLEU with Solidity support, featuring result caching, web dashboard, and comprehensive testing.

## 🚀 Quick Start

### 1. Install Dependencies

```bash
# Install Python dependencies
pip install tree-sitter tree-sitter-solidity

# Or if using conda
conda install -c conda-forge tree-sitter
```

### 2. Run Validations with Web Dashboard

```bash
# Run all validations and start web server
python run_validation.py --server

# Run validations only (no server)
python run_validation.py

# Run with custom port
python run_validation.py --server --port 8080

# Run server in background
python run_validation.py --server --background
```

### 3. View Results

- **Web Dashboard**: http://localhost:8000/reports/dashboard.html
- **Results API**: http://localhost:8000/api/results
- **Results Directory**: `experiments/results/`

## 📋 Features

### ✅ Unified Entry Point
- Single script (`run_validation.py`) handles all validation scenarios
- Combines testing and web server functionality
- Proper argument parsing with help documentation

### ✅ Result Caching
- Automatic caching of validation results
- MD5 hash-based cache keys for test pairs
- Prevents redundant computations
- Cache invalidation when results change

### ✅ Web Dashboard
- Interactive web interface for viewing results
- Real-time updates every 30 seconds
- File comparison with side-by-side diffs
- Filtering and search capabilities
- Responsive design

### ✅ Comprehensive Testing
- **Basic Contract Validations**: Test against dataset contracts
- **AST Validations**: Abstract Syntax Tree matching tests
- **DataFlow Validations**: Data flow graph matching tests
- **Section 3 Tests**: Specialized validation scenarios

## 🧪 Testing Scenarios

### Basic Contract Validations
- `test_basic_contract.sol` vs all files in `dataset/basic_contracts/`
- Tests basic contract patterns and structures

### AST Validations
- `ast_hyp.sol` vs `ast_ref.sol`
- Tests Abstract Syntax Tree matching capabilities

### DataFlow Validations
- `df_hyp_bad.sol` vs `df_ref.sol`
- `df_hyp_good.sol` vs `df_ref.sol`
- `df_hyp.sol` vs `df_ref.sol`
- Tests Data Flow Graph matching with intermediate variables

## 📊 Understanding Results

### Metrics
- **CodeBLEU Score**: Overall similarity score (0-1)
- **N-gram Match**: Token-level similarity
- **Weighted N-gram**: Keyword-weighted similarity
- **Syntax Match**: AST structure similarity
- **DataFlow Match**: Data dependency similarity

### Score Interpretation
- **0.8-1.0**: EXCELLENT - Matches patterns very well
- **0.6-0.8**: GOOD - Follows patterns well
- **0.4-0.6**: FAIR - Some patterns followed
- **0.0-0.4**: POOR - Doesn't follow patterns

## 🔧 Advanced Usage

### Command Line Options

```bash
python run_validation.py [OPTIONS]

Options:
  --server              Start web server after running validations
  --port PORT           Port for web server (default: 8000)
  --host HOST           Host for web server (default: localhost)
  --background          Run server in background (don't block)
  --no-cache            Disable result caching
  -h, --help            Show help message
```

### Examples

```bash
# Run validations and start web server
python run_validation.py --server

# Run validations only (no server)
python run_validation.py

# Run validations and start server on custom port
python run_validation.py --server --port 8080

# Run validations and start server in background
python run_validation.py --server --background

# Run validations without caching
python run_validation.py --no-cache
```

## 📁 Directory Structure

```
experiments/
├── run_validation.py              # Main validation runner
├── validation_dataset/            # Test files
│   ├── test_basic_contract.sol
│   ├── ast_hyp.sol
│   ├── ast_ref.sol
│   ├── df_hyp_bad.sol
│   ├── df_hyp_good.sol
│   ├── df_hyp.sol
│   └── df_ref.sol
├── dataset/                       # Reference datasets
│   └── basic_contracts/
│       ├── sample_000.sol
│       ├── sample_001.sol
│       └── ...
├── results/                       # Validation results
│   ├── pair_*.json               # Individual results
│   └── cache_*.json              # Cached results
├── reports/                       # Web dashboard
│   ├── dashboard.html
│   └── dashboard.js
└── test/                         # Additional test scripts
    ├── basic_contract_validator.py
    └── test_codebleu.py
```

## 🔍 Verifying Caching Works

### Test Caching Functionality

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

### Cache Invalidation

The cache automatically invalidates when:
- Test content changes
- Reference content changes
- CodeBLEU algorithm changes (different scores)

## 🐛 Troubleshooting

### Common Issues

1. **Import Error: codebleu**
   ```bash
   # Ensure codebleu-main is in the correct location
   ls -la ../codebleu-main/codebleu/
   ```

2. **Port Already in Use**
   ```bash
   # Use different port
   python run_validation.py --server --port 8080
   ```

3. **Cache Issues**
   ```bash
   # Clear cache
   rm -f results/cache_*.json
   ```

4. **Web Dashboard Not Loading**
   ```bash
   # Check if server is running
   curl http://localhost:8000/api/results
   ```

### Debug Mode

```bash
# Run with verbose output
python -v run_validation.py --server

# Check Python path
python -c "import sys; print('\n'.join(sys.path))"
```

## 📈 Performance

### Caching Benefits
- **First Run**: ~30-60 seconds (full validation)
- **Subsequent Runs**: ~5-10 seconds (cached results)
- **Cache Hit Rate**: ~95% for unchanged test pairs

### Memory Usage
- **Validation Runner**: ~50MB
- **Web Server**: ~20MB
- **Cache Storage**: ~1-5MB per test pair

## 🔄 Integration with CI/CD

### GitHub Actions Example

```yaml
name: CodeBLEU Validation

on: [push, pull_request]

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Set up Python
        uses: actions/setup-python@v2
        with:
          python-version: '3.9'
      - name: Install dependencies
        run: |
          pip install tree-sitter tree-sitter-solidity
      - name: Run validations
        run: |
          cd experiments
          python run_validation.py
      - name: Upload results
        uses: actions/upload-artifact@v2
        with:
          name: validation-results
          path: experiments/results/
```

## 📚 Documentation

- **CHANGELOG.md**: Complete history of changes
- **FRIDAY_25_JULY_2025_IMPROVEMENTS.md**: Detailed analysis of improvements
- **QUICK_SUMMARY_25_JULY_2025.md**: Executive summary
- **README_RESULTS.md**: Results visualization documentation

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with `python run_validation.py`
5. Submit a pull request

## 📄 License

This project is part of the CodeBLEU Solidity integration research. 