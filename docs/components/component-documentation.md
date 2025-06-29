# CodeBLEU Component Documentation

This document provides a detailed description of each major file and component in the CodeBLEU project. 
It explains the purpose, internal structure, and interactions of each part, helping contributors and users understand how the system works and how to extend it.

## codebleu/

- **__main__.py**
  - *Purpose*: CLI entry point for running CodeBLEU from the command line.
  - *Details*: Parses command-line arguments, loads input files, and calls the main metric calculation logic. Useful for batch evaluation and scripting.
  - *Interactions*: Imports `calc_codebleu` from `codebleu.py` and handles user I/O.

- **codebleu.py**
  - *Purpose*: Main orchestration logic for calculating the CodeBLEU metric.
  - *Details*: Defines the `calc_codebleu` function, which takes references, predictions, language, and weights as input. 
               It loads the appropriate parser and keywords, calls each sub-metric (BLEU, weighted n-gram, syntax, dataflow), and aggregates the results.
  - *Key Functions*: `calc_codebleu`
  - *Interactions*: Imports and uses `bleu.py`, `weighted_ngram_match.py`, `syntax_match.py`, `dataflow_match.py`, and `utils.py`.

- **bleu.py**
  - *Purpose*: Implements standard BLEU score calculation for code.
  - *Details*: Adapts the BLEU metric from natural language processing to code, handling tokenization and n-gram matching.
  - *Key Functions*: `corpus_bleu`, `sentence_bleu`
  - *Interactions*: Used by `codebleu.py` for the n-gram match component.

- **weighted_ngram_match.py**
  - *Purpose*: Implements weighted n-gram BLEU, using language keyword files for weighting.
  - *Details*: Assigns higher weights to tokens that are language keywords, making the metric more sensitive to syntactic correctness.
  - *Key Functions*: `corpus_bleu`, `sentence_bleu`
  - *Interactions*: Loads keywords from `keywords/` and is called by `codebleu.py`.

- **syntax_match.py**
  - *Purpose*: Calculates syntax (AST) match using tree-sitter parsers.
  - *Details*: Parses code into ASTs and compares their structure to measure syntactic similarity.
  - *Key Functions*: `calc_syntax_match`, `corpus_syntax_match`
  - *Interactions*: Uses tree-sitter via `utils.py` and calls language-specific DFGs from `parser/DFG.py`.

- **dataflow_match.py**
  - *Purpose*: Calculates data flow match using language-specific DFG logic.
  - *Details*: Extracts Data Flow Graphs from code and compares them to measure semantic similarity.
  - *Key Functions*: `calc_dataflow_match`, `corpus_dataflow_match`
  - *Interactions*: Uses tree-sitter via `utils.py` and calls language-specific DFGs from `parser/DFG.py`.

- **utils.py**
  - *Purpose*: Utility functions, including language selection and tree-sitter parser loading.
  - *Details*: Provides `get_tree_sitter_language` for dynamic parser loading, sequence padding utilities, and other helpers.
  - *Key Functions*: `get_tree_sitter_language`, `pad_sequence`
  - *Interactions*: Used throughout the codebase for language and parser management.

## codebleu/keywords/

- **c.txt, c_sharp.txt, cpp.txt, go.txt, java.txt, javascript.txt, php.txt, python.txt, ruby.txt, rust.txt**
  - *Purpose*: Each file contains the list of keywords for its respective language.
  - *Details*: Used by the weighted n-gram BLEU calculation to assign higher weights to important tokens. Easy to extend for new languages.
  - *Interactions*: Loaded at runtime by `weighted_ngram_match.py`.

## codebleu/parser/

- **DFG.py**
  - *Purpose*: Contains Data Flow Graph (DFG) extraction logic for each supported language.
  - *Details*: Each language has a function (e.g., `DFG_python`, `DFG_java`, etc.) that traverses the AST and extracts variable assignments, control flow, and data dependencies.
  - *Key Functions*: `DFG_python`, `DFG_java`, `DFG_csharp`, etc.
  - *Interactions*: Called by `dataflow_match.py` and `syntax_match.py` for DFG and AST analysis.
  - *Extensibility*: To add a new language, implement a new DFG function and update the function mapping.

- **utils.py**
  - *Purpose*: Helper functions for tree traversal, token extraction, and comment removal in parsed code.
  - *Details*: Provides functions like `tree_to_token_index`, `remove_comments_and_docstrings`, and others for AST manipulation.
  - *Interactions*: Used by DFG functions and syntax/dataflow match modules.

- **__init__.py**
  - *Purpose*: Exports DFG and utility functions for use in the main codebase.
  - *Details*: Imports and exposes all DFG and utility functions, making them available for import elsewhere.

## Interactions

- `codebleu.py` imports and uses all metric modules and utility functions, acting as the central coordinator.
- `syntax_match.py` and `dataflow_match.py` use tree-sitter via `utils.py` and call language-specific DFGs from `parser/DFG.py`.
- Weighted n-gram BLEU loads keywords from the appropriate file in `keywords/`.
- All parsing and DFG logic is centralized in `parser/`, making it easy to extend and maintain.

## Example Flow

1. User calls `calc_codebleu` (from `codebleu.py`).
2. The function loads the appropriate tree-sitter parser and keywords for the specified language.
3. It calls BLEU, weighted n-gram, syntax, and dataflow match modules, each of which processes the code in a different way.
4. Syntax and dataflow modules use DFG and parser utilities to analyze code structure and semantics.
5. Results from all metrics are aggregated and returned as a single score.

## Design Considerations
- **Modularity**: Each metric and language-specific logic is in its own file, making the system easy to extend and maintain.
- **Extensibility**: Adding a new language typically requires only a new keyword file and a new DFG function.
- **Separation of Concerns**: Parsing, metric calculation, and data management are clearly separated.
- **Reusability**: Utility functions and parser logic are shared across metrics, reducing code duplication. 