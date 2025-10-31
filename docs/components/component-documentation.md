# CodeBLEU Component Documentation

This document summarises the major modules that ship with the Solidity-enabled CodeBLEU distribution. Each section highlights the module purpose, key entry points, and how the components collaborate when running evaluations or the dashboard.

## `codebleu/`

- **`__main__.py`**
  - *Purpose*: CLI entry point for CodeBLEU metric calculation.
  - *Details*: Parses command-line arguments, loads reference/prediction files, and invokes `calc_codebleu`.
  - *Interactions*: Imports `calc_codebleu` from `codebleu.py` and the shared utility functions.

- **`codebleu.py`**
  - *Purpose*: Orchestrates the four CodeBLEU sub-metrics and aggregates the final score.
  - *Details*: Exposes `calc_codebleu(references, predictions, lang, weights)`; handles keyword loading, parser initialisation, and channel aggregation.
  - *Interactions*: Relies on `bleu.py`, `weighted_ngram_match.py`, `syntax_match.py`, `dataflow_match.py`, and `utils.py`.

- **`bleu.py`**
  - *Purpose*: Implements classic BLEU for token-level overlap.
  - *Details*: Provides corpus and sentence variants, reusing tokenisation helpers from `utils`.
  - *Interactions*: Called by `codebleu.py` for the n-gram channel.

- **`weighted_ngram_match.py`**
  - *Purpose*: Computes keyword-weighted BLEU scores.
  - *Details*: Loads language keyword files to emphasise syntax tokens during scoring.
  - *Interactions*: Uses `codebleu/keywords/*.txt`; invoked inside `calc_codebleu`.

- **`syntax_match.py`**
  - *Purpose*: Measures AST similarity using tree-sitter grammars.
  - *Details*: Normalises parse trees, including Solidity-specific constructs (modifiers, blockchain context, event definitions).
  - *Interactions*: Depends on `utils.get_tree_sitter_language` and parser helpers from `codebleu/parser/utils.py`.

- **`dataflow_match.py`**
  - *Purpose*: Calculates semantic similarity through Data Flow Graphs.
  - *Details*: Executes Solidity-aware extraction with a multi-level fallback strategy to preserve robustness.
  - *Interactions*: Calls `codebleu/parser/DFG.py` and shares traversal utilities with the syntax channel.

- **`utils.py`**
  - *Purpose*: Central utility hub for parser management and token helpers.
  - *Details*: Hosts language registration (`AVAILABLE_LANGS`, `get_tree_sitter_language`), token padding, and normalisation helpers.
  - *Interactions*: Imported across all metric channels and experiment scripts.

## `codebleu/keywords/`

Curated keyword lists per language, including the Solidity list used by the weighted n-gram channel. Updating a keyword file immediately influences weighting without modifying code.

## `codebleu/parser/`

- **`DFG.py`**
  - *Purpose*: Language-specific DFG extraction.
  - *Details*: Contains `DFG_<language>` functions; the Solidity variant tracks storage qualifiers, modifiers, and event flows.
  - *Interactions*: Invoked by `dataflow_match.py`.

- **`utils.py`**
  - *Purpose*: Shared parser helpers.
  - *Details*: Functions for AST traversal, token extraction, and comment removal.
  - *Interactions*: Used by both syntax and dataflow channels.

- **`__init__.py`**
  - *Purpose*: Re-exports DFG functions and utilities for convenience imports.

## `codebleu-main/evaluate_app/`

- **`app.py`**
  - *Purpose*: FastAPI service powering the interactive evaluation dashboard.
  - *Details*: Wraps the metric with REST endpoints for uploading contract pairs and viewing per-channel scores.

- **`requirements.txt`**
  - *Purpose*: Pins the runtime dependencies for the dashboard, including editable installation of the local CodeBLEU package and tree-sitter grammars.

- **`static/` & `templates/`**
  - *Purpose*: Front-end assets for the reporting interface.
  - *Details*: Provide chart visualisations and score breakdowns consumed by evaluation stakeholders.

## `experiments/`

- **`types of code similarities/`**
  - *Purpose*: Houses the curated datasets, evaluation harness, and documentation for the four Solidity similarity types (basic exact matches through functional redesigns).
  - *Key artefacts*: JSON result snapshots, `OfficialMetricsTester`, and the evaluation guide series.

- **`README.md`**
  - *Purpose*: High-level explanation of how to reproduce the benchmark pipeline, including virtual environment usage and tree-sitter troubleshooting references.

## `docs/`

- **Implementation Guides** (`solidity-integration.md`, `ai-classification-system.md`)
  - *Purpose*: Deep dives into the Solidity metric extension and the contract classification subsystem.

- **Architecture & Project Structure** (`architecture/project-structure.md`)
  - *Purpose*: Summarises repository layout for contributors onboarding to the project.

- **Dependencies** (`dependencies/external-dependencies.md`)
  - *Purpose*: Documents runtime and development dependencies, tree-sitter grammar requirements, and platform notes.

---

These components combine to provide a reproducible evaluation stack for Solidity-aware CodeBLEU scoring. For contribution guidance, consult `CONTRIBUTING.md` and open an issue describing the module you plan to modify. 