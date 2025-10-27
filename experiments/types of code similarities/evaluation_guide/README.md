# CodeBLEU Evaluation Guide

**Date**: October 2025  
**Purpose**: Documentation for CodeBLEU evaluation system

---

## Reading Order

This folder contains all evaluation documentation organized in logical reading order:

### **1. how_to_run_evaluation.md** - START HERE
**What it covers**: Step-by-step instructions for running the complete evaluation
- Prerequisites and dependencies
- Complete workflow from start to finish
- Expected output and troubleshooting
- Performance expectations

Read this first for execution instructions.

### **2. methodology.md** - Test Case Generation
**Content**: Test case generation methodology
- Reference generation process
- Four types of similarity testing
- Technical implementation
- Quality assurance

Explains how test cases were created.

### **3. results_analysis.md** - Results Interpretation
**Content**: Analysis of evaluation results
- Metric performance by similarity type
- Score explanations
- Cross-metric analysis
- Implications

Explains what the results indicate.

### **4. code_examples.md** - Code Examples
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

## Usage in Thesis

### Evaluation Chapter
- Results interpretation: `3_results_analysis.md`
- Code examples: `4_code_examples.md`

### Methodology Chapter
- Test case generation: `2_methodology.md`
- Transformation strategies

### Implementation Chapter
- Execution workflow: `1_how_to_run_evaluation.md`
- Testing approach

---

## Results Summary

### Test Cases
- Type 1: 846 pairs (comment/whitespace)
- Type 2: 846 pairs (variable renaming)
- Type 3: 45 pairs (structural modifications)
- Type 4: 41 pairs (functional similarity)
- Total: 1,778 pairs

### Evaluation (686 tests)
- Type 1: CodeBLEU 0.951, ROUGE-4 0.951, METEOR 0.963, BLEU 0.929
- Type 2: CodeBLEU 0.830, ROUGE-4 0.633, METEOR 0.939, BLEU 0.861
- Type 3: CodeBLEU 0.770, ROUGE-4 0.529, METEOR 0.862, BLEU 0.690
- Type 4: CodeBLEU 0.656, ROUGE-4 0.151, METEOR 0.727, BLEU 0.420
- Overall: CodeBLEU 0.869 (weighted average)

---
