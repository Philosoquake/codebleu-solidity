# AI-Based Contract Classification System
## Categorising Solidity Contracts for Evaluation Pipelines

**Maintainer**: Solidity CodeBLEU Team  
**Last Updated**: October 2025  
**Purpose**: Describe the automated classification subsystem that assigns Solidity contracts to four canonical categories used throughout the evaluation tooling.

---

## Overview

The evaluation toolkit relies on consistent contract categorisation to analyse CodeBLEU behaviour across representative smart-contract archetypes. This document details the automated classifier that labels contracts as **basic contracts**, **advanced contracts**, **complex contracts**, or **token contracts**, enabling filtered analytics, dashboards, and dataset curation.

---

## Problem Statement

Solidity datasets gathered from open repositories contain a wide range of patterns, from single-contract proxies to full protocol suites. Manual labelling does not scale and leads to inconsistent filtering in dashboards and reports. The classifier solves the following issues:

- Eliminates the “Unknown” category that previously dominated uploads.
- Enables per-category score tracking inside the dashboard and JSON exports.
- Provides confidence scores so that ambiguous files can be reviewed or excluded.

---

## Classification Taxonomy

The system maps each contract to one of the following categories:

- **Basic contracts**: Minimal utilities, access-control wrappers, or small helpers (<150 lines, limited inheritance).
- **Advanced contracts**: Feature-rich modules that combine multiple behaviours (for example upgradeable proxies, staking managers) without full protocol complexity.
- **Complex contracts**: Large-scale systems with numerous state variables, modifiers, and internal coordination (for example governance modules, protocol cores).
- **Token contracts**: ERC-20, ERC-721, ERC-1155, or derivative token implementations, typically inheriting from OpenZeppelin libraries.

Dataset summaries, dashboards, and evaluation guides use the same taxonomy to maintain consistency.

---

## Architecture

```mermaid
graph TD
    A[Contract Source] --> B[Pre-processing]
    B --> C[Feature Extraction]
    C --> D[Heuristic Scoring]
    D --> E[Category Selection]
    D --> F[Confidence Estimation]
    E --> G[Metadata Export]
    F --> G
```

1. **Pre-processing**: Normalises whitespace, removes comments, and extracts import/inheritance statements.
2. **Feature Extraction**: Captures keyword frequencies, structural attributes (function counts, modifier usage), and library dependencies.
3. **Heuristic Scoring**: Applies weighted rules across strong, regular, and weak indicator sets tailored to each category.
4. **Category Selection**: Chooses the highest-scoring category above a dynamic threshold. Ambiguous results fall back to manual review.
5. **Confidence Estimation**: Scales the score between 0 and 1 for downstream reporting.
6. **Metadata Export**: Stores category, confidence, and contributing signals alongside evaluation results.

---

## Indicator Library

The classifier maintains curated indicator sets per category:

- **Strong indicators (60%)**: High-confidence patterns such as canonical token interface functions, governance hooks, upgrade proxies, or complex modifier chains.
- **Regular indicators (30%)**: Common function/variable combinations, inheritance from well-known libraries, and storage density metrics.
- **Weak indicators (10%)**: Supporting hints including event naming conventions, comment keywords, or typical helper utilities.
- **Anti-patterns**: Signals that contradict the current category (for example token-like functions present in a contract dominated by governance logic).

All indicator lists live in `experiments/classification/signatures/` and are version-controlled to track provenance.

---

## Scoring Algorithm

```python
def score_contract(features, category_profile):
    base = (
        features.keyword_match * 0.25
        + features.strong_hits * 0.45
        + features.regular_hits * 0.20
        + features.weak_hits * 0.10
    )
    base *= 1 - min(features.anti_hits * 0.2, 0.8)
    base = adjust_for_size(base, features.loc)
    base = boost_for_libraries(base, features.libraries, category_profile)
    return min(base, 1.0)
```

Key behaviours:
- Size adjustments down-weight basic contracts that are unusually large or complex contracts that are very small.
- Library boosts reward matches with category-specific dependencies (for example OpenZeppelin token modules).
- Anti-pattern penalties prevent contradictory indicators from overwhelming the decision logic.

---

## Integration Points

- **Upload pipeline** (`experiments/types of code similarities/proper_reference_mapper.py`): Classifies each contract during ingestion and stores the label in comparison metadata.
- **Evaluation dashboard**: Displays category badges, aggregates per-category metrics, and filters charts.
- **Dataset exports**: JSON result files include `contract_category` and `category_confidence` fields for downstream analysis.
- **Documentation**: Guides and summaries reference the same taxonomy, ensuring consistent language across the repository.

---

## Performance Summary (Latest Evaluation)

- **Accuracy**: 95.1% correct labels across 103 manually validated contracts.
- **Confidence range**: 0.28 – 0.84 after calibration.
- **Distribution**:
  - Basic contracts: 26.2%
  - Advanced contracts: 18.4%
  - Complex contracts: 9.7%
  - Token contracts: 45.6%
  - Manual review required: 0.0% (remaining files were corrupted and excluded from evaluation)

Confidence thresholds are tuned so that borderline cases surface for manual inspection rather than receiving low-confidence automatic assignments.

---

## Maintenance Checklist

1. **Update indicator sets** when new Solidity patterns emerge (for example account-abstraction modules or new token standards).
2. **Recalibrate thresholds** after major library upgrades or dataset expansions.
3. **Review confidence drift** as part of quarterly evaluations; persistent low confidence suggests missing indicators.
4. **Synchronise documentation** whenever taxonomy or scoring logic changes.

---

## Future Enhancements

- Introduce language-model-assisted scoring (CodeBERT or similar) for ambiguous files while retaining interpretable heuristics as the primary signal.
- Add support for confidence explanations, surfacing which patterns contributed most to a classification.
- Extend coverage to multi-contract projects by aggregating indicators across dependency graphs.

Contributions are welcome. Please open an issue referencing this guide to propose rule updates, new indicator sources, or alternative classification strategies.