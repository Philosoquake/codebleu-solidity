# Tree-sitter Version Compatibility Guide

## Quick Start for This Repository

1. **Activate the project virtual environment** (or create it once):
   ```bash
   python -m venv venv        # create once
   source venv/bin/activate   # Windows: venv\Scripts\activate
   ```
2. **Install CodeBLEU in editable mode and pin the compatible parser versions:**
   ```bash
   pip install -e codebleu-main
   pip install "tree-sitter>=0.22.0,<0.26.0"
   pip install tree-sitter-solidity==1.2.12
   ```
3. **Run the scripts using the `OfficialMetricsTester` wrapper** that ships with the repo (see `experiments/types of code similarities/official_metrics.py`).
4. **Need context?** The root `README.md` has a “Virtual Environment & Tree-sitter Compatibility” section that walks through these steps and explains why they matter.

## The Problem

When using CodeBLEU with Solidity, you may encounter this warning:
```
Warning: Syntax match calculation failed for solidity: Incompatible Language version 15. Must be between 13 and 14
Warning: Dataflow match calculation failed for solidity: Incompatible Language version 15. Must be between 13 and 14
```

This results in syntax and dataflow scores being set to 0.000, which significantly affects the final CodeBLEU score.

## Root Cause

The issue stems from version incompatibilities between three components:
1. The tree-sitter core library
2. The tree-sitter-solidity grammar
3. The CodeBLEU framework's parser integration

CodeBLEU was originally developed with an older version of tree-sitter (versions 13-14), while tree-sitter-solidity requires a newer version (15+). This creates a conflict where:
- If you install the newer tree-sitter version needed by tree-sitter-solidity, CodeBLEU's parser fails
- If you install the older tree-sitter version needed by CodeBLEU, tree-sitter-solidity fails

## Solution Steps

### 1. Check Current Versions
```bash
pip freeze | grep tree-sitter
```
You should see something like:
```
tree-sitter==0.25.2
tree-sitter-solidity==1.2.12
```

### 2. Install Correct Versions
```bash
# First, uninstall any existing versions
pip uninstall tree-sitter tree-sitter-solidity

# Install the specific versions that work together
pip install "tree-sitter>=0.22.0,<0.26.0"
pip install tree-sitter-solidity==1.2.12
```

### 3. Use the Official Metrics Wrapper
Instead of using `calc_codebleu` directly, always use the `OfficialMetricsTester` class:

```python
from official_metrics import OfficialMetricsTester

def evaluate_pair(ref_code: str, cand_code: str) -> dict:
    tester = OfficialMetricsTester()
    return tester.calculate_codebleu(ref_code, cand_code)
```

### 4. Ensure Correct Import Path
When importing CodeBLEU, make sure to use the correct path:

```python
import sys
from pathlib import Path

# Add codebleu-main to path
sys.path.insert(0, str(Path(__file__).parent.parent.parent / "codebleu-main"))
```

### 5. Pass References Correctly
When calling `calculate_codebleu`, pass references as a list of lists:

```python
# WRONG
scores = calc_codebleu([ref_code], cand_code, "solidity")

# CORRECT
scores = tester.calculate_codebleu(ref_code, cand_code)  # OfficialMetricsTester handles the wrapping
```

## Prevention

1. **Always use virtual environments** to isolate dependencies:
```bash
python -m venv venv
source venv/bin/activate  # or `venv\Scripts\activate` on Windows
```

2. **Install in development mode** to ensure consistent paths:
```bash
pip install -e codebleu-main
```

3. **Use the official wrapper** instead of direct calls:
```python
from official_metrics import OfficialMetricsTester
tester = OfficialMetricsTester()
```

4. **Check pyproject.toml** for version constraints:
```toml
[tool.poetry.dependencies]
tree-sitter = ">=0.22.0,<0.26.0"
```

## Troubleshooting

If you still encounter version issues:

1. **Clean Installation**
```bash
# Remove all traces of tree-sitter
pip uninstall tree-sitter tree-sitter-solidity
rm -rf venv  # Delete the virtual environment
rm -rf codebleu-main/build  # Remove build artifacts

# Create fresh environment
python -m venv venv
source venv/bin/activate
pip install -e codebleu-main
```

2. **Version Verification**
```python
import tree_sitter
import tree_sitter_solidity

print(f"tree-sitter version: {tree_sitter.__version__}")
print(f"tree-sitter-solidity version: {tree_sitter_solidity.__version__}")
```

### 3. **Test with Minimal Example**
```python
from official_metrics import OfficialMetricsTester

def test_tree_sitter():
    ref = "function test() public {}"
    cand = "function test() public {}"
    
    tester = OfficialMetricsTester()
    result = tester.calculate_codebleu(ref, cand)
    
    print("Syntax score:", result.get("syntax_match_score"))
    print("Dataflow score:", result.get("dataflow_match_score"))

if __name__ == "__main__":
    test_tree_sitter()
```

## Why It Works in codebleu_evaluation.py

The main evaluation script works because:
1. It uses `OfficialMetricsTester` which properly initializes the parser
2. It correctly wraps references in a list of lists
3. It maintains consistent import paths through development installation
4. It uses the compatible tree-sitter version range

## Best Practices

1. Always use `OfficialMetricsTester` instead of direct `calc_codebleu` calls
2. Install CodeBLEU in development mode (`pip install -e`)
3. Use virtual environments to isolate dependencies
4. Follow the import path structure from the main evaluation script
5. Pass references in the correct format (let `OfficialMetricsTester` handle wrapping)
6. Check version constraints in `pyproject.toml` before installing dependencies

## Common Mistakes to Avoid

1.  Using `calc_codebleu` directly
2.  Installing latest versions without checking constraints
3.  Mixing global and virtual environment installations
4.  Incorrect import paths
5.  Wrong reference format
6.  Installing dependencies without development mode

Remember: When in doubt, look at how `codebleu_evaluation.py` does it and follow that pattern.

---

## Quick Recovery Checklist

If the warnings reappear or scores drop to zero, run through this sequence:

1. **Deactivate any active environment**: `deactivate` (if needed).
2. **Delete the old environment**: `rm -rf venv` (Windows: delete the folder via Explorer).
3. **Create a fresh environment and activate it**:
   ```bash
   python -m venv venv
   source venv/bin/activate   # Windows: venv\Scripts\activate
   ```
4. **Install the project and pin versions**:
   ```bash
   pip install -e codebleu-main
   pip install "tree-sitter>=0.22.0,<0.26.0"
   pip install tree-sitter-solidity==1.2.12
   ```
5. **Verify versions** with the short Python snippet shown above.
6. **Run the minimal `test_tree_sitter()` example** to confirm syntax/dataflow scores are non-zero.
7. **Proceed with your evaluation scripts** (e.g., `python experiments/types\ of\ code\ similarities/codebleu_evaluation.py`).

Following this checklist restores the environment to the known-good state used for the thesis results.
