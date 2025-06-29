# External Dependencies

This document provides a detailed overview of all external dependencies used in the CodeBLEU project, including their purpose, where they are used, and any platform-specific considerations. Understanding these dependencies is crucial for setting up the development environment, troubleshooting issues, and extending the project to new languages.

## Core Runtime Dependencies

- **tree-sitter** (>=0.22.0,<0.24.0)
  - **Purpose**: Tree-sitter is a parser generator tool and an incremental parsing library. In CodeBLEU, it is used to parse source code into Abstract Syntax Trees (ASTs) for a variety of programming languages. This enables the project to analyze code structure, extract data flow graphs, and perform syntax-based comparisons.
  - **Where Used**: Imported and used in `codebleu/utils.py` (for dynamic language loading), `codebleu/syntax_match.py` (for AST comparison), `codebleu/dataflow_match.py` (for DFG extraction), and `codebleu/parser/DFG.py` (for language-specific DFG logic).
  - **Why Needed**: Without tree-sitter, CodeBLEU would not be able to perform syntax or dataflow-based analysis, which are key to its improved correlation with human code evaluation.

- **setuptools** (>=61.0.0)
  - **Purpose**: Used for building, packaging, and distributing the project as a Python package. Required for installation and development workflows.
  - **Where Used**: Specified in `pyproject.toml` and used by the build system. Not directly imported in the codebase.

## Language-Specific Tree-sitter Packages

These are optional dependencies, one per supported language. Each provides the grammar and parser for a specific programming language, enabling tree-sitter to parse code in that language.

- **tree-sitter-python** (~=0.21)
- **tree-sitter-go** (~=0.21)
- **tree-sitter-javascript** (~=0.21)
- **tree-sitter-ruby** (~=0.21)
- **tree-sitter-php** (~=0.22)
- **tree-sitter-java** (~=0.21)
- **tree-sitter-c-sharp** (~=0.21)
- **tree-sitter-c** (~=0.21)
- **tree-sitter-cpp** (~=0.22)
- **tree-sitter-rust** (~=0.21)

  - **Where Used**: Dynamically imported in `codebleu/utils.py` by the `get_tree_sitter_language` function. This function selects and loads the correct parser based on the language specified by the user. All parsing and DFG logic in the project depends on these packages being available for the relevant language.
  - **Why Needed**: To support parsing and analysis for each language. If a language-specific package is not installed, CodeBLEU will raise an error when that language is requested.
  - **Extending**: To add a new language, install the corresponding tree-sitter package and add logic to `get_tree_sitter_language`.

## Development and Testing Dependencies

These dependencies are not required for end users, but are essential for developing, testing, and maintaining the project.

- **pytest** (>=7.0.0,<9.0.0): Unit testing framework.
- **pytest-cov** (>=4.0.0,<7.0.0): Code coverage reporting for tests.
- **pytest-mock** (>=3.0.0,<4.0.0): Mocking utilities for tests.
- **pytest-timeout** (>=2.0.0,<3.0.0): Timeout support for long-running tests.
- **black** (==24.10.0): Code formatter for consistent style.
- **mypy** (>=1.0.0,<2.0.0): Static type checker for Python.
- **flake8** (>=6.0.0,<8.0.0): Linting for code quality.
- **ruff** (>=0.5.1,<0.10.0): Fast Python linter.
- **isort** (>=5.0.0,<6.0.0): Import sorting for code style.
- **nltk** (>=3.0.0,<4.0.0): Natural Language Toolkit, used for some sequence utilities.
- **types-tree-sitter**: Type stubs for tree-sitter, used for type checking.

  - **Where Used**: All development and test dependencies are used in the `tests/` directory or as part of the development workflow (e.g., pre-commit hooks, CI/CD pipelines).
  - **Best Practices**: Install these dependencies in a development environment or virtual environment. They are not needed for end users who only want to run CodeBLEU.

## Where Dependencies Are Used

- **tree-sitter** and language packages: All code parsing, AST, and DFG logic (core metric calculation). If any are missing, the relevant language will not be supported.
- **pytest** and related: All files in the `tests/` directory, as well as CI/CD workflows.
- **nltk**: Used in `codebleu/utils.py` for sequence padding and tokenization utilities.
- **black, mypy, flake8, ruff, isort**: Used for code formatting, linting, and type checking. Not required at runtime.

## Platform-Specific Notes

- **MacOS (M1/ARM64)**: Precompiled tree-sitter grammars may not be available for ARM64. You may need to build them manually from source using pip and the GitHub repository for the relevant language.
- **Windows**: C++ build tools (such as Visual Studio Build Tools) may be required to build tree-sitter grammars.
- **Linux**: GCC and build-essential packages are required for building tree-sitter grammars. Manylinux wheels are supported for most dependencies.

## Installation Examples

- **Install all supported languages and development dependencies:**
  ```bash
  pip install codebleu[all,test]
  ```
- **Install for a specific language (e.g., Python):**
  ```bash
  pip install codebleu tree-sitter-python
  ```
- **Manual installation for unsupported platforms:**
  ```bash
  pip install git+https://github.com/tree-sitter/tree-sitter-python.git
  ```

## Troubleshooting

- If you encounter errors about missing tree-sitter language packages, ensure you have installed the correct package for your language.
- For build errors on MacOS or Windows, check that you have the necessary build tools installed.
- For issues with code formatting or linting, ensure all development dependencies are installed and up to date.

## Extending Dependencies

- To add support for a new language, add the relevant tree-sitter package to the optional dependencies in `pyproject.toml`, add a keyword file, and update the parser logic in `utils.py` and `parser/DFG.py`.