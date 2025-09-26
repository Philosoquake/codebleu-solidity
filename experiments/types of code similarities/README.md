# Types of Code Similarities - CodeBLEU-Solidity Extension

This folder contains the implementation of the **Types of Code Similarity** testing framework for Solidity smart contracts.

##  **What This Implements**

### **4 Types of Code Similarity:**
- **Type 1**: Exactly the same code, except for comments and whitespace
- **Type 2**: Code with renamed variables  
- **Type 3**: Code with further modifications (added, removed, or reordered statements)
- **Type 4**: Code that is functionally similar but has syntactic variations

### **Additional Evaluation Metrics (Academically Sound):**
- **ROUGE-4**: Based on Lin (2004) - Recall-Oriented Understudy for Gisting Evaluation (4-gram)
- **METEOR**: Based on Banerjee & Lavie (2005) - Metric for Evaluation of Translation with Explicit ORdering
- **BLEU**: Based on Papineni et al. (2002) - Bilingual Evaluation Understudy (complementing CodeBLEU)

All metrics follow original research paper formulas and are properly bounded between 0.0 and 1.0.

### **Enhanced Solidity Optimizations:**
- **Variable Normalization**: Maps semantically equivalent variable names (e.g., `userBalance` → `balance`)
- **Structural Normalization**: Normalizes Solidity-specific constructs (contract definitions, variable types)
- **Enhanced Keywords**: Comprehensive Solidity keyword recognition (150+ keywords)
- **Improved Dataflow**: Better handling of augmented assignments and semantic equivalence

### **Dataflow Graph Comparison:**
- Compare identifiers in dataflow graphs
- Compare function calls if no identifiers are present

##  **Files in This Folder**

- `run_similarity_analysis.py` - **🎯 MAIN ENTRY POINT** - Single command for complete analysis
- `code_similarity_analyzer.py` - Core similarity analysis engine
- `similarity_test_runner.py` - Main runner for comprehensive similarity tests
- `similarity_test_generator.py` - Generator for test cases covering all 4 similarity types
- `similarity_test_cases.json` - Generated test cases (14 comprehensive test cases)
- `similarity_results/` - Directory containing test results and analysis
- `README.md` - This documentation file

##  **How to Use**

### **Single Command - Recommended:**
```bash
cd "experiments/types of code similarities"

# Run complete analysis (generates test cases + runs analysis + saves results)
python run_similarity_analysis.py

# Quick analysis (faster, core metrics only)
python run_similarity_analysis.py --quick

# Force regenerate test cases
python run_similarity_analysis.py --regenerate
```

### **🔧 Advanced Usage (Individual Components):**
```bash
# Generate test cases only
python similarity_test_generator.py

# Run comprehensive analysis only
python similarity_test_runner.py --test-type all

# Run similarity analysis only
python similarity_test_runner.py --test-type similarity

# Run individual analyzer only
python code_similarity_analyzer.py
```

### **✨ Key Benefits:**
- **One command does everything**: `python run_similarity_analysis.py`
- **Automatic workflow**: Generates test cases → Runs analysis → Saves results
- **Smart detection**: Uses existing test cases or generates new ones as needed
- **Multiple modes**: Quick (fast) or comprehensive (detailed) analysis

### **Test Types Available:**
- `--test-type all` - Run all similarity tests (similarity + dataset + integration)
- `--test-type similarity` - Run only code similarity type tests
- `--test-type dataset` - Run tests on existing dataset
- `--test-type integration` - Run integration tests

##  **Test Cases**

The system includes **14 comprehensive test cases** covering all 4 similarity types:

- **Type 1**: 2 test cases (exact match with comments/whitespace differences)
- **Type 2**: 3 test cases (variable renaming scenarios)  
- **Type 3**: 4 test cases (structural modifications)
- **Type 4**: 5 test cases (functional similarity with syntactic variations)

##  **Integration with Existing System**

This implementation:
-  **Does NOT modify** your existing CodeBLEU validation system
-  **Uses your existing** CodeBLEU calculation
-  **Adds new metrics** alongside your existing ones
-  **Maintains compatibility** with your current workflow

##  **Results and Analysis**

### **Latest Performance (With Optimizations):**
- **Type 1 (Exact Match)**: 100% accuracy (perfect detection)
- **Type 2 (Variable Renaming)**: 77.1% average CodeBLEU score (+2.4% improvement)
- **Type 3 (Structural Changes)**: 64.0% average CodeBLEU score (+0.6% improvement)
- **Type 4 (Functional Similarity)**: 32.0% average CodeBLEU score (+1.2% improvement)
- **Overall Average**: 64.3% CodeBLEU score (+0.9% improvement)
- **Classification Accuracy**: 100% (perfect similarity type detection)

Results are saved in the `similarity_results/` directory with:
- Detailed similarity analysis for each test case
- Metric comparisons (ROUGE-4, METEOR, BLEU, CodeBLEU)
- Classification reasoning and explanations
- Comprehensive statistical summaries

##  **Documentation**

- **`IMPLEMENTATION_APPROACH.md`** - Complete explanation of our implementation approach, metric calculations, and academic rationale
- **`LIBRARY_COMPARISON.md`** - Comparison between our custom implementation and standard libraries
- See `RESULTS_ANALYSIS.md` in the main folder for scientific analysis
- See `CODEBLEU_SOLIDITY_IMPLEMENTATION.md` in the main folder for technical implementation details

##  **For Thesis**

This implementation provides:
1. **Complete implementation** of all supervisor requirements
2. **Comprehensive test cases** covering all 4 similarity types
3. **Multiple evaluation metrics** for thorough analysis
4. **Scientific interpretation** of results for thesis writing
5. **Integration analysis** showing how new metrics complement existing CodeBLEU

##  **Documentation**

- See `TESTING_FRAMEWORK_GUIDE.md` in the main folder for detailed usage instructions
- See `RESULTS_ANALYSIS.md` in the main folder for scientific analysis
- See `CODEBLEU_SOLIDITY_IMPLEMENTATION.md` in the main folder for technical implementation details
