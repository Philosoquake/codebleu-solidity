# CodeBLEU Testing Guide

This guide explains how to test the CodeBLEU functionality for Solidity code evaluation.

## Quick Test

Run the main test script from the root directory:

```bash
python test_codebleu.py
```

This will:

- Test CodeBLEU with simple Solidity code samples
- Test CodeBLEU with actual dataset files
- Show individual scores for each component (BLEU, weighted n-gram, syntax, dataflow)

## Comprehensive Test

For more detailed testing, run the comprehensive test from the experiments directory:

```bash
cd experiments
python test_codebleu.py
```

This includes:

- Simple code testing
- Actual dataset file testing
- Custom weights testing (focusing on BLEU and weighted n-gram)

## Expected Output

The tests will show:

1. **BLEU Score (ngram_match)**: Token-level similarity (0.0 - 1.0)
2. **Weighted N-gram Score**: Keyword-aware similarity (0.0 - 1.0)
3. **Syntax Match Score**: AST-based similarity (0.0 when tree-sitter not available)
4. **Dataflow Match Score**: Data flow similarity (0.0 when tree-sitter not available)
5. **Total CodeBLEU Score**: Weighted combination of all components

## Notes

- Syntax and dataflow scores will be 0.0 because tree-sitter language support for Solidity is not available
- BLEU and weighted n-gram scores will work normally
- Warnings about syntax/dataflow failures are expected and can be ignored
- The system gracefully handles missing tree-sitter support

## Custom Weights

You can modify the weights in the test scripts to focus on specific components:

```python
# Default weights: (BLEU, weighted_ngram, syntax, dataflow)
weights = (0.25, 0.25, 0.25, 0.25)

# Focus only on BLEU and weighted n-gram
weights = (0.5, 0.5, 0.0, 0.0)
```
