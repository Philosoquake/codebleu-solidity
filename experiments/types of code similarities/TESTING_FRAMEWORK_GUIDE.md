# Testing Framework for Code Similarity Analysis
## Bachelor Thesis Implementation

## Overview

This guide explains how to use the testing framework that implements the **Types of Code Similarity** and additional evaluation metrics for analyzing Solidity smart contracts.

## Implementation Requirements

### 1. Types of Code Similarity (4 Types)
- **Type 1**: Exactly the same code, except for comments and whitespace
- **Type 2**: Code with renamed variables
- **Type 3**: Code with further modifications (added, removed, or reordered statements)
- **Type 4**: Code that is functionally similar but has syntactic variations

### 2. Additional Evaluation Metrics
- **ROUGE-4**: Recall-Oriented Understudy for Gisting Evaluation (4-gram)
- **METEOR**: Metric for Evaluation of Translation with Explicit ORdering
- **BLEU**: Bilingual Evaluation Understudy (complementing CodeBLEU)

### 3. Dataflow Graph Comparison
- Compare identifiers in dataflow graphs
- Compare function calls if no identifiers are present

## Files Added

The following files have been added to the `experiments/types of code similarities/` directory:

1. **`code_similarity_analyzer.py`** - Core similarity testing framework
2. **`similarity_test_generator.py`** - Comprehensive test cases for all 4 similarity types
3. **`similarity_test_runner.py`** - Main runner that integrates everything
4. **`run_similarity_analysis.py`** - Single entry point for complete analysis
5. **`README.md`** - Usage documentation

## How to Run the Tests

### Quick Start

```bash
cd "experiments/types of code similarities"

# Run complete analysis (recommended)
python run_similarity_analysis.py

# Run quick analysis
python run_similarity_analysis.py --quick

# Run comprehensive analysis
python similarity_test_runner.py --test-type all
```

### Individual Components

```bash
# Generate test dataset
python similarity_test_generator.py

# Run similarity tests only
python code_similarity_analyzer.py
```

## Understanding the Results

### Similarity Type Classification

The system automatically classifies code pairs into one of the 4 types based on:

- **ROUGE-4 F1 Score**: Measures n-gram overlap
- **METEOR Score**: Measures semantic similarity
- **BLEU Score**: Measures precision of n-grams
- **CodeBLEU Score**: Your existing metric
- **Dataflow Analysis**: Identifier and function call similarity

### Classification Logic

```python
# Type 1: Exact match (high scores across all metrics)
if (rouge_f1 > 0.9 and meteor_score > 0.9 and bleu_overall > 0.9 and 
    identifier_f1 > 0.9 and codebleu_score > 0.9):
    return 1

# Type 2: Variable renaming (high structural similarity, lower identifier similarity)
if (rouge_f1 > 0.7 and meteor_score > 0.7 and bleu_overall > 0.7 and 
    identifier_f1 < 0.6 and codebleu_score > 0.7):
    return 2

# Type 3: Structural modifications (moderate similarity across metrics)
if (rouge_f1 > 0.4 and meteor_score > 0.4 and bleu_overall > 0.4 and 
    codebleu_score > 0.4 and codebleu_score < 0.8):
    return 3

# Type 4: Functional similarity (low structural similarity, but some functional overlap)
if (rouge_f1 < 0.4 or meteor_score < 0.4 or bleu_overall < 0.4 or 
    codebleu_score < 0.4):
    return 4
```

## Test Cases Included

### Type 1: Exact Match (Comments/Whitespace)
- Basic contract with different comments
- Token contract with different formatting
- Same logical structure, only comments/whitespace differ

### Type 2: Variable Renaming
- Basic variable renaming (`userBalance` → `accountBalance`)
- Function parameter renaming (`firstNumber` → `a`)
- Complex variable renaming (`voterWeights` → `participantWeights`)

### Type 3: Structural Modifications
- Added statements (new variables, additional logic)
- Removed statements (simplified functions)
- Reordered statements (different execution order)
- Mixed modifications (combination of above)

### Type 4: Functional Similarity
- Different algorithms for same functionality (iterative vs recursive factorial)
- Different implementation approaches (different string concatenation methods)
- Different data structures (array vs mapping)
- Different contract patterns (simple vs with modifiers)
- Different error handling (require vs revert)

## Output Files

Results are saved in the `thesis_results/` directory:

- **`thesis_comprehensive_results_YYYYMMDD_HHMMSS.json`** - Complete results
- **`thesis_similarity_results_YYYYMMDD_HHMMSS.json`** - Similarity test results
- **`thesis_test_cases.json`** - Generated test cases

## Integration with Existing System

The new system **adds** functionality by:
- Using the existing CodeBLEU calculation
- Integrating with the existing validation runner
- Adding new metrics alongside the existing ones
- Providing additional analysis capabilities

## Example Output

```json
{
  "test_id": 1,
  "test_name": "type1_basic_comments",
  "reference_name": "type1_basic_ref",
  "similarity_type": 1,
  "similarity_type_name": "Exact Match (Comments/Whitespace)",
  "metrics": {
    "rouge_4": {
      "rouge_4_precision": 0.95,
      "rouge_4_recall": 0.95,
      "rouge_4_f1": 0.95
    },
    "meteor": {
      "meteor_score": 0.92
    },
    "bleu": {
      "bleu_1": 0.98,
      "bleu_2": 0.96,
      "bleu_3": 0.94,
      "bleu_4": 0.92,
      "bleu_overall": 0.95
    },
    "codebleu": 0.94,
    "dataflow_analysis": {
      "dataflow_identifiers": {
        "precision": 0.90,
        "recall": 0.90,
        "f1_score": 0.90
      },
      "dataflow_function_calls": {
        "precision": 0.95,
        "recall": 0.95,
        "f1_score": 0.95
      }
    }
  }
}
```

## For My Thesis Writing

This framework provides us with:

1. **Comprehensive Metrics**: ROUGE-4, METEOR, BLEU alongside CodeBLEU
2. **Systematic Classification**: Automatic classification into 4 similarity types
3. **Dataflow Analysis**: Detailed analysis of identifiers and function calls
4. **Statistical Analysis**: Average scores, distributions, and comparisons
5. **Integration Results**: How new metrics compare with existing CodeBLEU

## Troubleshooting

### Common Issues

1. **Import Errors**: Make sure you're in the `experiments/` directory
2. **Missing Dependencies**: The system uses your existing CodeBLEU installation

### Getting Help

If you encounter issues:
1. Check that all files are in the `experiments/` directory
2. Verify your existing CodeBLEU system works (`python run_validation.py`)
3. Run individual components to isolate issues

## Next Steps for Your Thesis

1. **Run the comprehensive tests**: `python thesis_runner.py --test-type all`
2. **Analyze the results**: Review the generated JSON files
3. **Compare metrics**: See how ROUGE-4, METEOR, BLEU compare with CodeBLEU
4. **Document findings**: Use the results in my thesis writing
5. **Validate classifications**: Check if the automatic type classification makes sense


