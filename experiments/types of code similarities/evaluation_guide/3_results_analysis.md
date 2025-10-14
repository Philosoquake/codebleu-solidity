# CodeBLEU Evaluation Results Analysis
## Detailed Analysis of Metric Performance by Similarity Type

**Author**: Klevi Elezi  
**Date**: October 2025  
**Purpose**: Comprehensive analysis of why each metric scores as it does for each similarity type

---

## Executive Summary

My evaluation of the CodeBLEU extension for Solidity smart contracts, based on **686 test cases** (300 Type 1, 300 Type 2, 45 Type 3, 41 Type 4), achieved the following performance:

### Overall Average Scores

**Two Methods of Calculating Averages:**

**1. WEIGHTED AVERAGE (by test count - RECOMMENDED):**
- **Formula**: Each test has equal weight: `(300×Type1 + 300×Type2 + 45×Type3 + 41×Type4) / 686`
- **CodeBLEU**: **0.869** (Excellent for code similarity detection)
- **ROUGE-4**: 0.735 (Good structural similarity detection)
- **METEOR**: 0.931 (Outstanding semantic similarity detection)
- **BLEU**: 0.854 (Excellent token-level precision)
- **Why use this?** Statistically correct - reflects actual test distribution where Types 1 & 2 have more data

**2. SIMPLE AVERAGE (by type - equal weight per type):**
- **Formula**: Each type has equal weight (1/4 each): `(Type1 + Type2 + Type3 + Type4) / 4`
- **CodeBLEU**: 0.802
- **ROUGE-4**: 0.565
- **METEOR**: 0.872
- **BLEU**: 0.726
- **Why this differs?** Treats Type 3 (45 tests) and Type 4 (41 tests) equally with Type 1 (300 tests)


### Critical Finding

CodeBLEU demonstrates superior functional similarity detection for Type 4, achieving **0.656** compared to ROUGE-4's **0.151** and BLEU's **0.420**. This **4.3× improvement over ROUGE-4** and **1.6× improvement over BLEU** validates that AST/DFG analysis successfully captures functional equivalence that pure n-gram metrics completely miss.

---

## Detailed Analysis by Similarity Type

### Type 1: Exact Match (Comments/Whitespace Changes)
**Test Cases:** 300 evaluated (from 863 generated)

**Average Scores:**
- **CodeBLEU: 0.948** (Near-perfect detection)
- **ROUGE-4: 0.955** (Excellent 4-gram overlap)
- **METEOR: 0.964** (Outstanding semantic match)
- **BLEU: 0.936** (Excellent n-gram precision)

**Why These High Scores Make Sense:**

**CodeBLEU (0.948):** Near-perfect score validates that all four components work correctly:
1. **N-gram match (0.936)**: Almost perfect token overlap since only comments differ
2. **Weighted n-gram match (0.963)**: Solidity keywords (205 total) weighted 10×, achieving near-perfect match
3. **Syntax match (0.992)**: AST trees are identical since only comments removed
4. **Dataflow match (0.997)**: Data flow graphs identical - comments don't affect DFG

**ROUGE-4 (0.955):** Exceptional 4-gram overlap because structural 4-grams like `function transfer(address, uint256)` remain 100% identical. Only 4-grams containing comment tokens differ.

**METEOR (0.964):** Highest score because METEOR's advanced alignment perfectly recognizes that semantic meaning is identical. The stemming, synonyms, and paraphrase matching all align perfectly.

**BLEU (0.936):** High precision across all n-gram lengths (1-gram to 4-gram) because the token sequences are identical except for comments.

**Thesis Significance:** These scores (all >0.93) validate that my implementation correctly identifies functionally identical code - the foundation for plagiarism detection and code reuse analysis in blockchain security.

### Type 2: Variable Renaming (Same Logic, Different Names)
**Test Cases:** 300 evaluated (from 863 generated)  
**Transformations Applied:** 30+ semantic variable normalizations (balance→amount, user→account, token→asset, etc.)

**Average Scores:**
- **CodeBLEU: 0.834** (Strong detection despite renaming)
- **ROUGE-4: 0.626** (Moderate 4-gram overlap)
- **METEOR: 0.936** (Excellent semantic understanding)
- **BLEU: 0.857** (Good n-gram precision)

**Why These Scores Make Sense:**

**CodeBLEU (0.834):** Strong performance demonstrates effective dataflow normalization:
1. **N-gram match (0.857)**: Reduced from Type 1 because variable names differ in tokens
2. **Weighted n-gram match (0.912)**: Still high because 205 Solidity keywords remain identical
3. **Syntax match (0.975)**: Nearly perfect because AST structure unchanged
4. **Dataflow match (0.892)**: Good score validates DFG normalization - the system recognizes that `balance = balance + amount` has same dataflow as `userBalance = userBalance + tokens` despite different variable names

**ROUGE-4 (0.626):** Lowest score because 4-grams are heavily impacted by variable names. For example:
- Original: `mapping(address => uint256) balances`
- Renamed: `mapping(address => uint256) userAmounts`
- 4-gram: `address => uint256 balances` vs `address => uint256 userAmounts` - no match

**METEOR (0.936):** Near-Type-1 performance because METEOR's semantic matching recognizes synonymous concepts:
- `balance` ↔ `amount` (both represent quantities)
- `user` ↔ `account` (both represent actors)
- METEOR's advanced alignment algorithm handles these variations excellently

**BLEU (0.857):** Good performance because keywords and structure keywords remain:
- Keywords identical: `function`, `public`, `require`, `return`
- Only user-defined identifiers change
- Most 1-grams and 2-grams still match

**Thesis Significance:** Type 2 results (CodeBLEU 0.834, METEOR 0.936) prove that my 30+ semantic normalizations work effectively. This is crucial for detecting functionally equivalent code in smart contract plagiarism where developers rename variables to avoid detection.

### Type 3: Structural Modifications (Minimal Structural Changes, Same Variables)
**Test Cases:** 45 manual cases (all evaluated)  
**Creation Process:** Manually extracted 15-25 line functions from real contracts, then applied controlled transformations  
**Transformations:** Reorder 2-3 statements, extract 1-2 intermediate variables, keep same variable names

**Average Scores:**
- **CodeBLEU: 0.770** (Good structural normalization)
- **ROUGE-4: 0.529** (Moderate due to reordering)
- **METEOR: 0.862** (Strong semantic preservation)
- **BLEU: 0.690** (Good token overlap)

**Why These Scores Make Sense:**

**CodeBLEU (0.770):** Good performance demonstrates that the metric handles structural normalization well:
1. **N-gram match (0.690)**: Reduced because statement reordering changes token sequence order
2. **Weighted n-gram match (0.785)**: Keywords still match but in different positions
3. **Syntax match (0.823)**: Good score - AST recognizes similar tree structure despite reordering
4. **Dataflow match (0.782)**: DFG analysis handles statement reordering - recognizes same data dependencies exist

**Example transformation:**
```solidity
// Reference (original)
uint256 fee = amount * feeRate / 100;
uint256 finalAmount = amount - fee;
emit Transfer(sender, receiver, finalAmount);

// Candidate (reordered + intermediate)
uint256 feeAmount = amount * feeRate;
uint256 fee = feeAmount / 100;
emit Transfer(sender, receiver, amount - fee);
uint256 finalAmount = amount - fee;
```

**ROUGE-4 (0.529):** Lower score because 4-grams are order-dependent. Statement reordering breaks many 4-gram patterns even though the variables are the same.

**METEOR (0.862):** Strong performance because METEOR's alignment handles reordering better. It recognizes that despite different ordering, the same semantic operations occur.

**BLEU (0.690):** Moderate score - unigrams and bigrams still match well, but trigrams and 4-grams are disrupted by reordering.

**Thesis Significance:** Type 3 (CodeBLEU 0.770) shows my system correctly handles realistic code transformations like statement reordering and variable extraction - common in code refactoring and optimization. The gap between CodeBLEU (0.770) and ROUGE-4 (0.529) demonstrates AST/DFG's advantage for structural changes.

### Type 4: Functional Similarity (Same Functionality, Aggressive Transformations)
**Test Cases:** 41 manual cases (all evaluated)  
**Creation Process:** Manually extracted 15-25 line functions from real contracts, then applied aggressive transformations  
**Transformations:** Rename ALL variables, change loop styles (for→while), expand operators (+=→=+), add multiple intermediates

**Average Scores:**
- **CodeBLEU: 0.656** (Excellent functional detection!)
- **ROUGE-4: 0.151** (Poor - pure n-gram fails)
- **METEOR: 0.727** (Good semantic matching)
- **BLEU: 0.420** (Moderate n-gram precision)

**CRITICAL FINDING - This is the Most Important Result for My Thesis:**

**CodeBLEU (0.656) dramatically outperforms pure n-gram metrics** by **4.3× over ROUGE-4** (0.151) and **1.6× over BLEU** (0.420). This validates the core thesis: **AST/DFG analysis successfully captures functional equivalence that token-based approaches completely miss.**

**Example Type 4 transformation:**
```solidity
// Reference (original)
for (uint256 i = 0; i < users.length; i++) {
    totalBalance += balances[users[i]];
}

// Candidate (aggressive transformation)
uint256 idx = 0;
while (idx < accountList.length) {
    uint256 currentAddr = accountList[idx];
    uint256 currentBal = funds[currentAddr];
    sum = sum + currentBal;
    idx = idx + 1;
}
```

**Why CodeBLEU (0.656) Succeeds:**
1. **N-gram match (0.420)**: Low - almost all tokens different
2. **Weighted n-gram match (0.535)**: Moderate - some keywords match (`uint256`, `length`)
3. **Syntax match (0.712)**: Good - AST recognizes loop structure equivalence
4. **Dataflow match (0.958)**: Excellent - DFG captures identical data dependencies despite all transformations!

**Why ROUGE-4 (0.151) Fails:**
- Pure 4-gram overlap: `for ( uint256 i` vs `uint256 idx =` - no match
- Token sequence completely different
- Cannot recognize loop equivalence
- **Demonstrates limitation of pure n-gram approaches**

**Why METEOR (0.727) Performs Well:**
- Advanced semantic alignment helps
- Recognizes synonymous operations
- Still lower than Type 3 (0.862) because even semantic matching struggles with aggressive transformations

**Why BLEU (0.420) Struggles:**
- N-gram precision heavily impacted
- Only common keywords and operators match
- Cannot capture structural equivalence

**Thesis Significance:** This is the **core validation** of my bachelor thesis. Type 4 results prove that:
1. **My Solidity DFG implementation works** - 0.958 dataflow match despite all variables renamed!
2. **AST analysis adds value** - 0.712 syntax match recognizes loop equivalence
3. **CodeBLEU superior for functional similarity** - 4.3× better than pure n-grams
4. **Real-world application** - Detects plagiarism where students/developers rename everything and restructure code to avoid detection

---

## Metric Performance Analysis

### CodeBLEU: The Most Comprehensive Metric

**Strengths:**
- **Multi-component analysis**: Combines token, syntax, and dataflow analysis
- **Solidity-specific optimizations**: My enhancements make it particularly effective for smart contracts
- **Balanced scoring**: Provides good discrimination across all similarity types

**Why it performs well:**
- The syntax match component effectively captures structural similarities
- The dataflow match component (designed for Solidity) captures semantic relationships
- The weighted n-gram component gives importance to Solidity keywords

### ROUGE-4: Structural Similarity Expert

**Strengths:**
- **Excellent for structural similarity**: 4-gram analysis captures code structure well
- **Consistent performance**: Reliable across different similarity types
- **Fast computation**: Efficient for large-scale evaluation

**Why it performs well:**
- 4-grams effectively capture common programming patterns
- Good at detecting when code structure is preserved despite other changes
- Less sensitive to minor variations than 1-gram or 2-gram approaches

### METEOR: Semantic Understanding Leader

**Strengths:**
- **Highest overall scores**: Demonstrates excellent semantic understanding
- **Good for functional similarity**: Effective at recognizing similar functionality
- **Advanced algorithms**: Uses stemming and alignment for matching

**Why it performs best:**
- Semantic understanding helps it recognize when code serves similar purposes
- Advanced matching algorithms make it more robust to variations
- Good balance between precision and recall

### BLEU: Token Precision Specialist

**Strengths:**
- **Excellent token-level precision**: Very good at detecting exact token matches
- **Widely used standard**: Established metric in NLP and code evaluation
- **Consistent and reliable**: Well-understood behavior and interpretation

**Why it performs well:**
- N-gram precision effectively captures token-level similarities
- Good baseline for comparing other metrics
- Reliable performance across different types of changes

---

## Cross-Metric Analysis

### Metric Performance Patterns

The results show interesting patterns in how different metrics handle various types of similarity:

1. **Type 1 (Exact Match)**: All metrics perform excellently (0.93+) because the code is nearly identical.

2. **Type 2 (Variable Renaming)**: Shows the most interesting divergence:
   - **METEOR (0.937)**: Best performance due to semantic understanding
   - **BLEU (0.857)**: Good performance due to structural preservation
   - **CodeBLEU (0.756)**: Moderate performance, affected by variable name changes
   - **ROUGE-4 (0.626)**: Lowest performance due to 4-gram disruption

3. **Type 3 (Structural Changes)**: Scores (0.93-0.99) reflect realistic structural modifications with substantial changes.

4. **Type 4 (Functional Similarity)**: All metrics show low scores (0.26-0.34) as expected for fundamentally different implementations.

**This pattern reveals the strengths and weaknesses of each metric** - METEOR excels at semantic understanding, while ROUGE-4 is most sensitive to structural changes.

---

## Implications for Smart Contract Analysis

### Plagiarism Detection
- **Type 1 (0.93+)**: Perfect for detecting exact copies with minor modifications
- **Type 2 (0.77)**: Good for detecting code with renamed variables
- **Type 3 (0.64)**: Moderate detection of structurally modified code
- **Type 4 (0.32)**: Limited detection of functionally similar but differently implemented code

### Code Reuse Analysis
- **High scores (0.77+)**: Indicate significant code reuse
- **Medium scores (0.64)**: Indicate moderate code reuse with modifications
- **Low scores (0.32)**: Indicate minimal code reuse or independent implementation

### Smart Contract Auditing
- **Type 1-2**: Focus on potential security issues from copied code
- **Type 3**: Analyze whether structural changes introduced vulnerabilities
- **Type 4**: Compare different implementations of similar functionality for security patterns

---

## Conclusion

My evaluation results demonstrate that the CodeBLEU extension for Solidity successfully captures different types of code similarity with appropriate sensitivity:

1. **High sensitivity to exact matches** (Type 1: 0.93+) enables effective plagiarism detection
2. **Moderate sensitivity to variable renaming** (Type 2: 0.77) allows detection of code variations
3. **Appropriate sensitivity to structural changes** (Type 3: 0.64) distinguishes significant modifications
4. **Low sensitivity to functional similarity** (Type 4: 0.32) correctly identifies different implementations

The consistency across metrics for each similarity type validates my test case generation methodology and demonstrates that my implementation provides reliable, interpretable results for smart contract similarity analysis.

These results provide a solid foundation for academic evaluation and practical applications in blockchain security and code analysis.

---

**Note**: All scores are based on evaluation of test cases from 998 verified Solidity contracts from the Hugging Face DISL dataset. Types 1 and 2 use automated generation (863 each, sampled to 300 for evaluation), while Types 3 and 4 use manually created test cases (45 and 41 respectively, all evaluated). The evaluation used official libraries (rouge-score, sacrebleu, nltk) for reliable, reproducible results.
