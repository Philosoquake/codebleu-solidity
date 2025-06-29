# Project Structure

This document provides a comprehensive overview of the structure of the CodeBLEU project, explaining the purpose and relationships of each major directory and file. Understanding this structure is essential for contributing to the project, extending it to new languages, or integrating it into other systems.

## Main Directories

- `codebleu-main/codebleu/` — **Core implementation of CodeBLEU**
  - Contains all the main logic for the CodeBLEU metric, including BLEU, weighted n-gram, syntax, and dataflow match calculations. This is the heart of the project.
- `codebleu-main/codebleu/parser/` — **Language-specific parsing and data flow graph logic**
  - Houses the logic for extracting Data Flow Graphs (DFGs) from code in different languages, as well as utilities for working with syntax trees. This separation allows for easy extension to new languages.
- `codebleu-main/codebleu/keywords/` — **Keyword lists for each supported language**
  - Contains plain text files, one per language, listing reserved words and keywords. These are used to weight n-gram matches more heavily for language-specific tokens, improving the metric's correlation with human judgment.
- `codebleu-main/tests/` — **Test suite for the project**
  - Contains unit and integration tests for all major components. Ensures correctness and stability as the project evolves.
- `codebleu-main/evaluate_app/` — **Example or web evaluation app**
  - (If present) Provides a web interface or example scripts for evaluating code using CodeBLEU. Useful for demonstrations and user-facing tools.
- `docs/` — **Documentation**
  - Contains all project documentation, including architecture, dependencies, integration guides, and component-level docs. This folder is essential for onboarding new contributors and users.

## Key Files in `codebleu-main/codebleu/`

- `__main__.py` — CLI entry point. Allows users to run CodeBLEU from the command line, making the tool accessible for scripting and automation.
- `codebleu.py` — Main orchestration for CodeBLEU metric calculation. This file coordinates the calculation of all sub-metrics and aggregates them into the final score.
- `bleu.py` — BLEU score implementation. Provides standard n-gram BLEU calculation, adapted for code.
- `weighted_ngram_match.py` — Weighted n-gram BLEU implementation. Enhances BLEU by giving more importance to language keywords.
- `syntax_match.py` — Syntax tree (AST) match logic. Uses tree-sitter to compare the structure of code, not just its tokens.
- `dataflow_match.py` — Data flow match logic. Compares the logical flow of data in code, capturing deeper semantic similarities.
- `utils.py` — Utility functions (including language and parser selection). Centralizes helper functions, such as loading the correct tree-sitter parser for a given language.

## Key Files in `codebleu-main/codebleu/parser/`

- `DFG.py` — Data Flow Graph logic for each language. Contains a function for each supported language to extract its DFG from the syntax tree. This modular approach makes it easy to add new languages.
- `utils.py` — Parser utilities. Provides functions for traversing syntax trees, extracting tokens, and removing comments/docstrings.
- `__init__.py` — Exports DFG and utility functions. Ensures that the main codebase can easily import all necessary parser logic.

## Key Files in `codebleu-main/codebleu/keywords/`

- `*.txt` — One file per language, listing keywords for weighted n-gram BLEU. These files are simple to extend for new languages and are critical for the weighted BLEU calculation.

## Other Important Files

- `pyproject.toml` — Project configuration and dependencies. Defines the build system, dependencies, and metadata for the project. Central to Python packaging and reproducibility.
- `MANIFEST.in` — Packaging data inclusion. Specifies which files should be included in the source distribution, ensuring that all necessary data (like keyword files) is packaged.
- `README.md` — Project overview and usage. The first place new users and contributors look for information about the project.
- `LICENSE` — License information. Specifies the terms under which the project can be used and contributed to.
- `.github/` — CI/CD workflows. Contains GitHub Actions workflows for testing, building, and publishing the package. Ensures code quality and automates releases.

## Example Directory Tree

This tree illustrates the organization of the main components. Subfolders (like `keywords/` and `parser/`) are used to keep language-specific and parsing logic modular and maintainable.

```
codebleu-main/
├── codebleu/
│   ├── bleu.py
│   ├── codebleu.py
│   ├── dataflow_match.py
│   ├── keywords/
│   ├── parser/
│   ├── syntax_match.py
│   ├── utils.py
│   └── weighted_ngram_match.py
├── tests/
├── docs/
├── pyproject.toml
├── README.md
└── ...
```

## Design Rationale

- **Separation of Concerns**: By splitting metric logic, parser logic, and language data, the project is easy to extend and maintain.
- **Extensibility**: Adding a new language typically requires only a new keyword file and a new DFG function, with minimal changes elsewhere.
- **Testability**: The dedicated tests directory and modular design make it straightforward to write and run tests for each component.
- **Documentation**: The docs folder ensures that all technical and user-facing documentation is kept up to date and accessible. 