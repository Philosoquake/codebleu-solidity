# CodeBLEU Evaluation Guide

Documentation for the evaluation toolkit. Files are organised for easy navigation:

### **1. how_to_run_evaluation.md**
**What it covers**: Step-by-step instructions for running the complete evaluation
- Prerequisites and dependencies
- Complete workflow from start to finish
- Expected output and troubleshooting
- Performance expectations

Read this first for execution instructions.

### **2. methodology.md**
**Content**: Test case generation methodology
- Reference generation process
- Four types of similarity testing
- Technical implementation
- Quality assurance

Explains how test cases were created.

### **3. results_analysis.md**
**Content**: Analysis of evaluation results
- Metric performance by similarity type
- Score explanations
- Cross-metric analysis
- Implications

Explains what the results indicate.

### **4. code_examples.md**
**Content**: Concrete examples with Solidity code
- Code examples for each similarity type
- Before/after comparisons
- Score context
- Applications

Shows practical examples.

---

## Quick Reference

1. Run evaluation → `1_how_to_run_evaluation.md`
2. Understand methodology → `2_methodology.md`
3. Interpret results → `3_results_analysis.md`
4. See examples → `4_code_examples.md`

---

## Results Snapshot (latest run)

**Test case inventory**
- Type 1: 846 pairs (comments/whitespace)
- Type 2: 846 pairs (identifier renaming)
- Type 3: 45 pairs (manual structural edits)
- Type 4: 41 pairs (manual functional rewrites)
- Total represented in metadata: 1,778 pairs

**Evaluated sample (686 pairs, equal weights 0.25)**
- Type 1: CodeBLEU 1.000, ROUGE-4 0.998, METEOR 0.998, BLEU 0.993
- Type 2: CodeBLEU 0.831, ROUGE-4 0.635, METEOR 0.939, BLEU 0.862
- Type 3: CodeBLEU 0.770, ROUGE-4 0.529, METEOR 0.862, BLEU 0.690
- Type 4: CodeBLEU 0.656, ROUGE-4 0.151, METEOR 0.727, BLEU 0.420
- Weighted averages: CodeBLEU 0.890, ROUGE-4 0.758, METEOR 0.947, BLEU 0.882

---
