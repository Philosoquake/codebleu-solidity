# Solidity Integration Guide
## Enabling CodeBLEU for Smart Contracts

**Maintainer**: Solidity CodeBLEU Team  
**Last Updated**: October 2025  
**Purpose**: Document the engineering work required to extend CodeBLEU with native support for Solidity smart contracts.

---

## Overview

CodeBLEU ships with first-class Solidity support in this repository. The integration follows the original four-channel metric design and adds language-specific parsing, keyword weighting, syntax normalisation, and data-flow extraction tailored to contract-oriented code. This guide explains how the extension is structured, the rationale for key design choices, and how to validate that the integration remains healthy.

---

## Language Registration

Solidity support is enabled through targeted changes in `codebleu/utils.py`:

- `AVAILABLE_LANGS` now lists `"solidity"`, which allows CLI and library callers to request the language without patching the core package.
- `get_tree_sitter_language()` imports `tree_sitter_solidity` on demand. The function returns a compiled grammar object that downstream components reuse for AST and DFG extraction.

```startLine:endLine:codebleu-main/codebleu/utils.py
AVAILABLE_LANGS = [
    "python", "java", "javascript", "c_sharp", "php",
    "ruby", "go", "rust", "c", "cpp", "solidity"
]
```
```endLine:endLine:codebleu-main/codebleu/utils.py
    elif lang == "solidity":
        import tree_sitter_solidity
        return Language(tree_sitter_solidity.language())
```

These changes ensure that every CodeBLEU entry point recognises Solidity and can initialise the correct parser automatically.

---

## Keyword Weighting

Weighted n-gram scoring depends on curated keyword lists. The file `codebleu/keywords/solidity.txt` contains 205 Solidity tokens grouped across core language constructs, data types, visibility modifiers, blockchain context, security idioms, and token standards. Higher weights help the metric penalise critical behavioural changes such as switching `public` to `private` or altering `storage` declarations while remaining tolerant to benign identifier renaming.

Key design notes:
- Tokens reflect Solidity 0.8.x syntax and common DeFi patterns.
- Keyword coverage stays in sync with the DISL dataset and OpenZeppelin libraries bundled with the evaluation suite.
- Adding new categories only requires editing the keyword file; the scoring logic does not need to change.

---

## Syntax Channel Adaptations

`codebleu/syntax_match.py` contains Solidity-specific normalisation to keep the AST comparison robust:

- Contract, struct, event, and modifier nodes are collapsed to semantically meaningful placeholders instead of raw identifier strings.
- Visibility modifiers (`public`, `internal`, etc.) map to a generic `visibility_modifier` symbol so that access-level adjustments influence the score without exaggerating lexical differences.
- Blockchain context members (`msg`, `block`, `tx`, `this`) normalise to `blockchain_context`, separating infrastructure calls from business logic.
- Commutative operations (for example `a + b` vs `b + a`) are sorted, which prevents the syntax channel from reporting false negatives on equivalent expressions.

These adjustments align Solidity parsing with the CodeBLEU paper’s intent—measure structural similarity rather than literal text equality.

---

## Data-Flow Enhancements

The Solidity implementation in `codebleu/parser/DFG.py` delivers language-aware data-flow graphs:

- State-variable declarations are tracked with storage qualifiers (`storage`, `memory`, `calldata`) so that persistence versus temporary scope influences the semantic comparison.
- Function definitions capture linked modifiers (for example `onlyOwner`, `nonReentrant`) as explicit edges, allowing access-control changes to register in the metric.
- Event definitions, external calls, and blockchain primitives contribute dedicated nodes to reflect interactions beyond the contract boundary.
- Binary expressions are canonicalised for commutative operators, mirroring the syntax channel’s ordering guarantees.

The resulting DFG retains fidelity even when contracts reorganise logic or introduce helper abstractions.

---

## Fallback and Resilience Strategy

Real-world smart contracts contain inline assembly, complex inheritance, and vendor macros. To keep evaluations resilient, `codebleu/dataflow_match.py` now layers three fallbacks:

1. **Full DFG extraction** using Solidity-specific handlers.
2. **Basic extraction** of assignments, function calls, and identifier flows when specialised parsing fails.
3. **Identifier-only traces** as a final degradation path, ensuring that downstream aggregation never receives `None` values.

This hierarchy guarantees that CodeBLEU finishes gracefully even when individual contracts stretch parser support. Empty DFGs are still valid inputs, preserving cross-metric comparisons.

---

## Evaluation Results (Latest Benchmark)

The current benchmark suite spans 686 Solidity comparisons sourced from the curated dataset in `experiments/types of code similarities`.

- **Weighted average (per comparison):**
  - CodeBLEU 0.890
  - BLEU 0.882
  - ROUGE-4 0.758
  - METEOR 0.947
- **Simple average (per type):**
  - CodeBLEU 0.814
  - BLEU 0.741
  - ROUGE-4 0.578
  - METEOR 0.882

Per-type CodeBLEU channel scores:
- Type&nbsp;1 exact matches: **1.000**
- Type&nbsp;2 identifier renames: **0.831**
- Type&nbsp;3 structural edits: **0.770**
- Type&nbsp;4 functional redesigns: **0.656**

These metrics are reflected across the documentation and the evaluation results JSON files shipped with the repository.

---

## Validation Checklist

To verify a local installation:

1. Install the repository in editable mode inside the project `venv`.
2. Pin `tree-sitter` and `tree-sitter-solidity` versions as described in `TREE_SITTER_VERSION_GUIDE.md`.
3. Run `python -m OfficialMetricsTester --language solidity` to execute the evaluation harness.
4. Confirm the resulting aggregates match the ranges above (±0.01 tolerance for floating-point variance).
5. Inspect the logs for fallback usage; persistent fallback level&nbsp;2 or 3 indicates parser drift that should be investigated.

---

## Maintenance Notes

- Regenerate the keyword list whenever Solidity introduces new reserved words or when major ecosystem libraries add canonical patterns.
- Rebuild the tree-sitter grammar if upgrading beyond the supported range documented in `codebleu-main/evaluate_app/requirements.txt`.
- Keep the evaluation dataset aligned with DISL and curated manual cases; new contract archetypes should be added with matching labels so the per-type analysis stays representative.
- Update this guide whenever the benchmark numbers, fallback strategy, or integration boundaries change.

---

## Future Enhancements

Planned quality-of-life improvements include:
- Expanding syntax normalisation for Yul/inline assembly blocks.
- Detecting security-specific flows (for example reentrancy guards) as first-class DFG nodes.
- Providing opt-in scoring profiles for DeFi-heavy projects versus infrastructure contracts.

Contribution ideas and pull requests are welcome—please open an issue referencing the relevant section of this guide to discuss proposed changes. 