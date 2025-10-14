# How to Run My CodeBLEU Evaluation
## Complete Guide for My Thesis Testing

**Author**: Klevi Elezi  
**Purpose**: Step-by-step guide to run the complete CodeBLEU evaluation I built for my bachelor thesis

---

## What This System Does

This is the complete evaluation system I built for my thesis. It generates systematic test cases from my 998 verified Solidity contracts and evaluates them using 4 different metrics.

**What I Get:**
- Comprehensive similarity analysis across 4 types of code similarity
- Results from 4 different evaluation metrics (CodeBLEU, ROUGE-4, METEOR, BLEU)
- Clear reference/candidate identification for my thesis documentation
- Statistical analysis for my academic writing

---

## Prerequisites

### Required Files
I need these 2 main files (they should already be in my `types of code similarities/` directory):

1. **`codebleu_evaluation.py`** - The main evaluation script I built that does everything
2. **`contract_reference_generator.py`** - Generates systematic test cases from my contracts

### Required Dependencies
I need to make sure I have these Python packages installed:

```bash
# Install all required packages
pip install tree-sitter tree-sitter-solidity rouge-score sacrebleu nltk flask

# If I get errors, I try:
pip install --upgrade pip
pip install rouge-score sacrebleu nltk
```

### My Dataset
The system expects my 998 verified Solidity contracts to be in:
```
experiments/dataset/
├── token_contracts/      # 807 files (ERC-20, ERC-721, etc.)
├── basic_contracts/      # 174 files (simple contracts)
├── advanced_contracts/   # 1 file (complex protocols)
├── complex_contracts/    # 0 files (multi-contract systems)
└── unknown/             # 16 files (unclassified)
```

---

## Complete Workflow

### Step 1: Navigate to the Right Directory
```bash
cd experiments/types\ of\ code\ similarities
```

### Step 2: Generate Test Cases (First Time Only)
**When I run this:**
- First time running the evaluation
- If I want fresh test cases
- If I want to regenerate my contract dataset

```bash
python contract_reference_generator.py
```

**What this does:**
- Reads all 998 contracts from my `dataset/` directory
- Generates automated test cases for Types 1 and 2 (863 each)
- Creates `.sol` files in `candidates/type1/` and `candidates/type2/` for inspection
- Saves metadata in `test_data/evaluation_test_cases.json`

**Expected output:**
```
CONTRACT REFERENCE GENERATOR
================================
Dataset Overview:
   - Total contracts: 998
   - Token contracts: 807
   - Basic contracts: 174
   - Advanced contracts: 1
   - Unknown: 16

Generating candidates...
Generated automated test cases:
   - Type 1 (Exact Match): 863 candidates
   - Type 2 (Variable Renaming): 863 candidates

Note: Types 3 and 4 use manually created test cases (86 total)

Candidates saved to: candidates/ and test_data/evaluation_test_cases.json
```

### Step 3: Run the Complete Evaluation
```bash
python codebleu_evaluation.py
```

**What this does:**
- Loads all test cases (1,812 total: 863 Type 1, 863 Type 2, 45 Type 3, 41 Type 4)
- Samples 300 from Types 1 & 2, uses all available manual cases for Types 3 & 4
- Runs all 4 metrics on each test case
- Calculates average scores for each similarity type
- Saves detailed results for thesis documentation

**Expected output:**
```
CODEBLEU EVALUATION - Solidity Extension
============================================

Loading references from: test_data/evaluation_test_cases.json
Loaded 1748 test cases
Sample: 622 tests
  Type 1: 300 tests (sampled from 863)
  Type 2: 300 tests (sampled from 863)
  Type 3: 45 tests (all available)
  Type 4: 41 tests (all available)

Processing 622 test cases...
------------------------------------------------------------
Processed 100/622 tests...
Processed 200/622 tests...
...
Completed processing 622 tests
============================================================

CODEBLEU EVALUATION RESULTS
============================================================

Type 1: Exact Match (Comments/Whitespace)
   Test Count: 300 tests
   Average Scores:
     - CodeBLEU: 0.948
     - ROUGE-4:  0.955
     - METEOR:   0.964
     - BLEU:     0.936

Type 2: Variable Renaming
   Test Count: 300 tests
   Average Scores:
     - CodeBLEU: 0.834
     - ROUGE-4:  0.626
     - METEOR:   0.936
     - BLEU:     0.857

Type 3: Structural Modifications
   Test Count: 45 tests
   Average Scores:
     - CodeBLEU: 0.770
     - ROUGE-4:  0.529
     - METEOR:   0.807
     - BLEU:     0.690

Type 4: Functional Similarity
   Test Count: 41 tests
   Average Scores:
     - CodeBLEU: 0.656
     - ROUGE-4:  0.151
     - METEOR:   0.727
     - BLEU:     0.420

Detailed results saved to: evaluation_results/codebleu_evaluation_results_20251009_220215.json

CodeBLEU evaluation completed!
```

---

## Understanding the Results

### The 4 Types of Similarity

**Type 1 (Exact Match)**: Same code, different comments/spacing
- **What it tests**: Can the system detect identical contracts?
- **Expected scores**: High (>0.8) across all metrics
- **Thesis significance**: Shows basic functionality works

**Type 2 (Variable Renaming)**: Same logic, different variable names
- **What it tests**: Does the system understand semantic equivalence?
- **Expected scores**: Medium-high (0.6-0.8)
- **Thesis significance**: Shows data flow analysis works

**Type 3 (Structural Modifications)**: Same logic with minimal structural changes
- **What it tests**: How well does the system handle statement reordering and variable extraction?
- **Expected scores**: Good (0.70-0.75)
- **Thesis significance**: Shows structural similarity detection with controlled transformations
- **Test cases**: 45 manually created from real contracts (15-25 lines each)

**Type 4 (Functional Similarity)**: Different implementation, same functionality
- **What it tests**: Can the system detect functional equivalence despite aggressive transformations?
- **Expected scores**: Moderate (0.55-0.65)
- **Thesis significance**: Shows AST/DFG analysis captures functional similarity
- **Test cases**: 41 manually created from real contracts (15-25 lines each)

### The 4 Metrics Explained

**CodeBLEU**: My version with Solidity support
- **What it measures**: Token similarity + syntax + data flow
- **Range**: 0.0 to 1.0 (higher = more similar)
- **Best for**: Overall code similarity

**ROUGE-4**: N-gram recall evaluation
- **What it measures**: How many 4-grams from reference appear in candidate
- **Range**: 0.0 to 1.0 (higher = more similar)
- **Best for**: Structural similarity

**METEOR**: Semantic similarity with explicit ordering
- **What it measures**: Semantic meaning with word order consideration
- **Range**: 0.0 to 1.0 (higher = more similar)
- **Best for**: Semantic equivalence

**BLEU**: Precision-based evaluation with brevity penalty
- **What it measures**: How precise the candidate is compared to reference
- **Range**: 0.0 to 1.0 (higher = more similar)
- **Best for**: Token-level precision

---

## Output Files Explained

### Main Results File
**Location**: `evaluation_results/codebleu_evaluation_results_TIMESTAMP.json`

**What it contains:**
- Complete results for all 686 evaluated test cases (300 Type 1, 300 Type 2, 45 Type 3, 41 Type 4)
- Detailed metadata for each test
- Statistical summaries by similarity type
- Performance metrics and timing information

**Structure:**
```json
{
  "analysis_metadata": {
    "timestamp": "2025-10-01T12:34:56",
    "total_tests": 1200,
    "analysis_type": "CodeBLEU Evaluation"
  },
  "type_distribution": {
    "Type 1": {
      "count": 300,
      "description": "Exact Match (Comments/Whitespace)",
      "average_scores": {
        "codebleu": 0.847,
        "rouge_4_f1": 0.823,
        "meteor": 0.912,
        "bleu": 0.856
      }
    },
    // ... other types
  },
  "overall_statistics": {
    "total_tests": 1200,
    "average_scores": {
      "codebleu": 0.697,
      "rouge_4_f1": 0.669,
      "meteor": 0.749,
      "bleu": 0.692
    }
  },
  "detailed_results": [
    // Individual test results...
  ]
}
```

### Generated Candidate Files
**Location**: `candidates/type1/`, `candidates/type2/`, `candidates/type3/`, `candidates/type4/`

**What they contain:**
- Actual `.sol` files for each test case
- Types 1 & 2: Automated candidates (863 each)
- Types 3 & 4: Manual candidates (45 Type 3, 41 Type 4)
- I can open these in any text editor to see the code
- Useful for understanding what my system is comparing
- Named clearly by type and source

### Test Case Metadata
**Location**: `test_data/evaluation_test_cases.json` and `test_data/manual_type3_type4.json`

**What it contains:**
- Metadata about all 1,812 test cases
- Information about which original contracts were used
- Similarity type classifications
- File paths and transformation details

---

## Troubleshooting

### Common Issues and Solutions

**Issue**: `ModuleNotFoundError: No module named 'rouge_score'`
```bash
# Solution: Install the missing package
pip install rouge-score
```

**Issue**: `ModuleNotFoundError: No module named 'tree_sitter_solidity'`
```bash
# Solution: Install tree-sitter packages
pip install tree-sitter tree-sitter-solidity
```

**Issue**: "No contracts found in dataset/"
```bash
# Solution: Check my dataset structure
ls -la experiments/dataset/
# Should show: basic_contracts/, token_contracts/, etc.
```

**Issue**: "No reference files found"
```bash
# Solution: Generate test cases first
python contract_reference_generator.py
```

**Issue**: Low scores across all metrics
- **Possible cause**: Contracts are too different
- **Solution**: Check that my dataset contains similar contract types
- **Expected**: Type 1 should have highest scores, Type 4 lowest

**Issue**: Very slow performance
- **Expected**: Large contracts (>1000 lines) take longer
- **Solution**: My system processes 686 tests, so it takes time
- **Tip**: I'll see progress updates every 100 tests

### Performance Expectations

**Processing Time:**
- **Small contracts** (<100 lines): ~0.1 seconds each
- **Medium contracts** (100-500 lines): ~0.5 seconds each
- **Large contracts** (500+ lines): ~1+ seconds each
- **Total time**: 8-15 minutes for 686 tests (depending on contract sizes and complexity)

**Memory Usage:**
- **Typical**: 100-500MB during processing
- **Peak**: Up to 1GB for very large contracts
- **Recommendation**: Close other applications if I have limited RAM

---

## Using Results in My Thesis

### Key Numbers I Can Highlight

1. **Test Case Distribution**: "1,812 total test cases: 863 automated (Types 1 & 2), 86 manual (Types 3 & 4)"

2. **Type-Specific Results**: "Type 1 (exact match) achieved 0.948 CodeBLEU score, demonstrating excellent detection of identical contracts"

3. **AST/DFG Superiority**: "For Type 4 (functional similarity), CodeBLEU (0.656) substantially outperformed n-gram metrics ROUGE (0.151) and BLEU (0.420), validating AST/DFG analysis"

4. **Statistical Significance**: "Results based on 998 verified Solidity contracts from Hugging Face DISL dataset"

### How I Can Present Results

**In my thesis, I can say:**
> "The evaluation used 1,812 test cases from 998 verified Solidity contracts. Types 1 and 2 employed automated generation (863 cases each), while Types 3 and 4 used manually created test cases (45 and 41 respectively, extracted from real contracts with 15-25 lines each). The evaluation sampled 300 cases from Types 1 and 2, and used all available manual cases for Types 3 and 4. Results demonstrate CodeBLEU's ability to detect functional similarity through AST/DFG analysis, substantially outperforming pure n-gram approaches for Type 4 cases."

### Example Tables for My Thesis

**Table: Average Scores by Similarity Type**
| Type | Description | CodeBLEU | ROUGE-4 | METEOR | BLEU |
|------|-------------|----------|---------|---------|------|
| 1 | Exact Match | 0.948 | 0.955 | 0.964 | 0.936 |
| 2 | Variable Renaming | 0.834 | 0.626 | 0.936 | 0.857 |
| 3 | Structural Modifications | 0.770 | 0.529 | 0.807 | 0.690 |
| 4 | Functional Similarity | 0.656 | 0.151 | 0.727 | 0.420 |

---

## Quick Reference Commands

```bash
# Navigate to evaluation directory
cd experiments/types\ of\ code\ similarities

# Generate fresh test cases (first time or after dataset changes)
python contract_reference_generator.py

# Run complete evaluation
python codebleu_evaluation.py

# Check results
ls -la evaluation_results/

# View generated candidates
ls -la candidates/type1/ | head -20

# Check test case metadata
ls -la test_data/
```

---

## Next Steps

After running the evaluation:

1. **Review Results**: Check the JSON file for detailed results
2. **Inspect Examples**: Look at some generated `.sol` files to understand test cases
3. **Analyze Patterns**: Look for any unexpected results or patterns
4. **Document Findings**: Use the results in my thesis evaluation section
5. **Consider Extensions**: Think about additional tests I might want to run

---

**Note**: This evaluation system uses a hybrid approach: automated generation for Types 1 and 2 (comment/whitespace and variable renaming) and manual creation for Types 3 and 4 (structural modifications and functional similarity). The manually created test cases ensure precise control over transformation quality and provide clear, thesis-ready examples for defense.
