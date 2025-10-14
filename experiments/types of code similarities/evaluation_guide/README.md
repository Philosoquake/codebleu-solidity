# CodeBLEU Evaluation Guide
## Complete Documentation for Thesis Evaluation

**Author**: Klevi Elezi  
**Date**: October 2025  
**Purpose**: Organized guide for understanding and running CodeBLEU evaluation

---

## Reading Order

This folder contains all evaluation documentation organized in logical reading order:

### **1. how_to_run_evaluation.md** - START HERE
**What it covers**: Step-by-step instructions for running the complete evaluation
- Prerequisites and dependencies
- Complete workflow from start to finish
- Expected output and troubleshooting
- Performance expectations

**Read this first** to understand how to run the evaluation system.

### **2. methodology.md** - UNDERSTAND THE APPROACH
**What it covers**: Detailed explanation of test case generation methodology
- Systematic reference generation process
- Four types of similarity testing
- Technical implementation details
- Quality assurance and validation

**Read this second** to understand how the test cases are generated and why.

### **3. results_analysis.md** - INTERPRET THE RESULTS
**What it covers**: Comprehensive analysis of evaluation results
- Detailed metric performance by similarity type
- Why each metric scores as it does
- Cross-metric analysis and patterns
- Implications for smart contract analysis

**Read this third** to understand what the results mean and how to interpret them.

### **4. code_examples.md** - SEE CONCRETE EXAMPLES
**What it covers**: Concrete examples with real Solidity code
- Actual code examples for each similarity type
- Before/after comparisons
- Score explanations with context
- Practical applications

**Read this fourth** to see concrete examples and understand the practical implications.

---

## Quick Start

1. **Want to run the evaluation?** → Read `1_how_to_run_evaluation.md`
2. **Want to understand the methodology?** → Read `2_methodology.md`
3. **Want to interpret results?** → Read `3_results_analysis.md`
4. **Want to see examples?** → Read `4_code_examples.md`

---

## For the Thesis

### **Evaluation Section**
- Use `3_results_analysis.md` for detailed results interpretation
- Use `4_code_examples.md` for concrete examples and code snippets
- Reference the scores and analysis directly

### **Methodology Section**
- Use `2_methodology.md` for explaining your test case generation approach
- Show the systematic reference generation process
- Explain the four types of similarity testing

### **Implementation Section**
- Reference `1_how_to_run_evaluation.md` for technical details
- Show the complete evaluation workflow
- Demonstrate the comprehensive testing approach

---

## Key Results Summary

**Test Case Distribution:**
- **Type 1**: 863 automated cases (comment/whitespace)
- **Type 2**: 863 automated cases (variable renaming)
- **Type 3**: 45 manual cases (minimal structural changes)
- **Type 4**: 41 manual cases (aggressive transformations)

**Performance by Similarity Type:**
- **Type 1 (Exact Match)**: CodeBLEU 0.948, ROUGE-4 0.955, METEOR 0.964, BLEU 0.936
- **Type 2 (Variable Renaming)**: CodeBLEU 0.834, ROUGE-4 0.626, METEOR 0.936, BLEU 0.857
- **Type 3 (Structural Modifications)**: CodeBLEU 0.770, ROUGE-4 0.529, METEOR 0.807, BLEU 0.690
- **Type 4 (Functional Similarity)**: CodeBLEU 0.656, ROUGE-4 0.151, METEOR 0.727, BLEU 0.420  
  **Critical Finding:** CodeBLEU outperforms pure n-grams by 4.3× (vs ROUGE-4) and 1.6× (vs BLEU)

---
