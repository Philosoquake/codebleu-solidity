# External Dependencies

This document provides a detailed overview of all external dependencies used in the Solidity-enabled CodeBLEU project. It focuses on runtime requirements, optional language grammars, and tools that support development and testing workflows.

## Core Runtime Dependencies

- **tree-sitter** (>=0.22.0,<0.26.0)
  - **Purpose**: Incremental parsing framework used to generate ASTs across supported languages.
  - **Where Used**: `codebleu/utils.py`, `codebleu/syntax_match.py`, `codebleu/dataflow_match.py`, and `codebleu/parser/DFG.py`.
  - **Notes**: Versions 0.26.0 and above introduce API changes that are not yet integrated; keep upgrades within the pinned range.

- **tree-sitter-solidity** (==1.2.12)
  - **Purpose**: Solidity grammar binding required for AST and DFG extraction.
  - **Where Used**: Loaded dynamically via `get_tree_sitter_language("solidity")`.
  - **Notes**: The pinned version matches the grammar used during benchmarking; regenerate parsers if upgrading.

- **setuptools** (>=61.0.0)
  - **Purpose**: Build backend for installation and packaging.
  - **Where Used**: Declared in `pyproject.toml`.

- **rouge-score**, **sacrebleu**, **nltk**
  - **Purpose**: Provide additional metric components (ROUGE-4, BLEU variants, token utilities) used by CodeBLEU.
  - **Where Used**: Imported by the metric channels and evaluation scripts.

## Language-Specific Grammars

Tree-sitter grammars for additional languages remain optional but recommended when evaluating multilingual code. Install the packages relevant to your use case:

- `tree-sitter-python`, `tree-sitter-go`, `tree-sitter-javascript`, `tree-sitter-ruby`, `tree-sitter-php`, `tree-sitter-java`, `tree-sitter-c-sharp`, `tree-sitter-c`, `tree-sitter-cpp`, `tree-sitter-rust`
  - **Where Used**: Dynamically loaded in `get_tree_sitter_language` when callers select the corresponding language.
  - **Extending**: Add new grammars by expanding `AVAILABLE_LANGS` and updating the loader logic.

## Dashboard (`evaluate_app`) Requirements

- **FastAPI**, **Uvicorn**, **Pydantic**
  - Provide the evaluation web service and request validation.
- **Plotly**, **Pandas**
  - Power the interactive charts and data summarisation.
- **Editable installation** (`-e ..` in `requirements.txt`)
  - Ensures the dashboard reuses the local CodeBLEU package updates without separate publishing steps.

Refer to `codebleu-main/evaluate_app/requirements.txt` for the canonical list and versions.

## Development and Testing Dependencies

Installed via extras or the repository’s development requirements:

- **pytest**, **pytest-cov**, **pytest-mock**, **pytest-timeout**: Unit tests, coverage, and reliability checks.
- **black**, **ruff**, **flake8**, **isort**, **mypy**: Formatting, linting, and static analysis.
- **types-tree-sitter**: Typing support for tree-sitter bindings.

Use a virtual environment (`python -m venv venv && source venv/bin/activate`) to isolate these tools from system Python installations.

## Platform Notes

- **macOS (Apple Silicon)**: Some grammars may require compilation from source. Ensure Xcode Command Line Tools are installed (`xcode-select --install`).
- **Windows**: Install Microsoft Build Tools or Visual Studio for C++ to compile native extensions.
- **Linux**: GCC/Clang and `build-essential` packages are required for compiling tree-sitter grammars. Manylinux wheels are available for common combinations.

## Installation Examples

```bash
# Core runtime for Solidity evaluation
pip install -e .
pip install "tree-sitter>=0.22.0,<0.26.0" tree-sitter-solidity==1.2.12

# Dashboard dependencies
pip install -r codebleu-main/evaluate_app/requirements.txt

# Development toolchain
pip install .[test,dev]
```

## Troubleshooting

- **Parser import errors**: Verify that the relevant tree-sitter grammar is installed and the pinned versions match the guidance above.
- **Build failures on upgrade**: Clean the build cache (`pip cache purge`) and reinstall within the supported version ranges.
- **Metric discrepancies**: Confirm that the same versions are used for both CLI evaluations and the dashboard; mismatched grammars can alter AST layouts and channel scores.

## Extensibility

When adding support for new languages or Solc releases:

1. Pin compatible tree-sitter versions and update `requirements` files.
2. Extend `AVAILABLE_LANGS` and the grammar loader in `codebleu/utils.py`.
3. Provide keyword lists and DFG handlers mirroring the Solidity approach.
4. Document changes in this file so contributors know which versions are supported.