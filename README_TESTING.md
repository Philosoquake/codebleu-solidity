# CodeBLEU Testing Guide

This guide explains how to test the CodeBLEU functionality for Solidity code evaluation in this repository.

---

## 1. Environment Setup

Before running any tests, activate the Python virtual environment:

```bash
cd codebleu-main
source venv/bin/activate
cd ..
```

---

## 2. Quick Test (Root Directory)

Run the main test script from the root directory:

```bash
python test_codebleu.py
```

This script will:
- Test CodeBLEU with simple Solidity code samples
- Test CodeBLEU with actual dataset files
- Show individual scores for each component (BLEU, weighted n-gram, syntax, dataflow)

---

## 3. Comprehensive Test (Experiments Directory)

For more detailed testing, run the comprehensive test from the `experiments` directory:

```bash
cd experiments
python test_codebleu.py
```

This includes:
- Simple code testing
- Actual dataset file testing
- Custom weights testing (focusing on BLEU and weighted n-gram)

---

## 4. Webserver & Results Dashboard

To visualize results and interact with the evaluation, you can run the webserver:

```bash
cd experiments
python demo_workflow.py
```

This will start a webserver and display a results dashboard in your browser.

---

## 5. Expected Output

The tests will show:

- **BLEU Score (ngram_match):** Token-level similarity (0.0 - 1.0)
- **Weighted N-gram Score:** Keyword-aware similarity (0.0 - 1.0)
- **Syntax Match Score:** AST-based similarity (0.0 when tree-sitter not available)
- **Dataflow Match Score:** Data flow similarity (0.0 when tree-sitter not available)
- **Total CodeBLEU Score:** Weighted combination of all components

---

## 6. Notes

- **Syntax and dataflow scores will be 0.0** because tree-sitter language support for Solidity is not available.
- BLEU and weighted n-gram scores will work normally.
- Warnings about syntax/dataflow failures are expected and can be ignored.
- The system gracefully handles missing tree-sitter support.

---

## 7. Custom Weights

You can modify the weights in the test scripts to focus on specific components.  
Look for the `weights` variable in `test_codebleu.py`:

```python
# Default weights: (BLEU, weighted_ngram, syntax, dataflow)
weights = (0.25, 0.25, 0.25, 0.25)

# Focus only on BLEU and weighted n-gram
weights = (0.5, 0.5, 0.0, 0.0)
```

---

## 8. Troubleshooting

- Make sure your virtual environment is activated.
- If you encounter port conflicts when running the webserver, kill the process using:
  ```bash
  lsof -ti:8000 | xargs kill -9
  ```

---

**For any issues or questions, please refer to the main README or contact the repository maintainer.**
