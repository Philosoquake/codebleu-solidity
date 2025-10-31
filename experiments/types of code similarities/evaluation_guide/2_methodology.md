# Methodology: Test Case Generation
## Systematic Reference Generation Process

This document describes how the evaluation benchmark constructs controlled Solidity similarity pairs.

---

## Overview

This document explains the methodology used to generate systematic test cases for evaluating the CodeBLEU extension for Solidity. The approach uses controlled variations of real contracts to create realistic similarity test cases.

---

## Rationale

### Limitations of Random Pairing
Random pairing of contracts has several issues:

1. **Uncontrolled Similarity**: Random pairs could be completely unrelated, making evaluation meaningless
2. **Inconsistent Results**: No way to predict or explain similarity scores
3. **Poor Discrimination**: All metrics might score similarly on random pairs
4. **Limited Insight**: Cannot understand why metrics perform as they do

### Why Systematic Generation
Systematic reference generation provides:
- **Controlled similarity levels**: Each type represents a specific similarity degree
- **Predictable results**: Expected score ranges for each similarity type
- **Meaningful comparison**: Can analyze why metrics score differently
- **Academic rigor**: Systematic approach suitable for thesis evaluation

---

## Dataset Foundation

### Source: Hugging Face DISL Dataset
- **Total contracts**: 998 verified Solidity contracts from real blockchain projects
- **Dataset composition**:
  - Token contracts (ERC-20/721/1155): 807 files (80.9%)
  - Basic contracts (storage, simple logic): 174 files (17.4%)
  - Advanced contracts (complex protocols): 1 file (0.1%)
  - Unknown/edge cases: 16 files (1.6%)
- **Quality**: Production-grade smart contracts with realistic patterns
- **Diversity**: Ranges from 50-line simple contracts to 1000+ line DeFi protocols
- **Authenticity**: Real code representing actual similarity challenges

### Contract Classification Process
AI-assisted classification groups the 998 contracts by complexity:
- **Token contracts (807)**: Standard ERC implementations with common patterns
  - Ideal for Types 1 & 2: Many similar implementations with variable naming variations
- **Basic contracts (174)**: Simple storage, access control, utility contracts
  - Used for: Extracting Type 3 & 4 reference functions
- **Advanced contracts (1)**: Complex multi-contract protocols
  - Reserved for: Edge case testing
- **Unknown (16)**: Contracts that don't fit standard categories
  - Used for: Ensuring robustness across unusual patterns

This systematic classification ensures balanced representation and realistic test diversity.

---

## Reference Generation Process

For each verified contract we create four variations:

1. **Type 1 Candidate**: Exact match with comment/whitespace changes
2. **Type 2 Candidate**: Variable renaming preserving structure
3. **Type 3 Candidate**: Structural changes preserving core logic (manual)
4. **Type 4 Candidate**: Functional similarity with different implementation (manual)

### Implementation Details

#### Type 1: Exact Match (Comments/Whitespace Changes)
- Automated script adjusts comments, SPDX headers, and whitespace.
- No executable code is altered; semantics remain identical.
- Observed CodeBLEU scores: typically 0.99–1.00.

#### Type 2: Variable Renaming (Same Logic, Different Names)
- Automated script applies consistent renaming based on predefined mappings (e.g., `owner → admin`, `value → amount`).
- Solidity keywords remain untouched; control flow stays identical.
- Observed CodeBLEU scores: ~0.80–0.85 with METEOR near 0.94.

#### Type 3: Structural Modifications (Manual)
- Manually curated library of 45 reference functions (15–25 lines each).
- Modifications include statement reordering, extracting intermediate variables, and small control-flow adjustments while keeping identifiers intact.
- Observed CodeBLEU scores: ~0.74–0.79.

#### Type 4: Functional Similarity (Manual)
- 41 functions rewritten manually to preserve behavior while changing implementation style.
- Techniques: rename every identifier, change loop constructs, expand compound operators, introduce intermediate variables.
- Observed CodeBLEU scores: ~0.63–0.67 (with data-flow scores often above 0.90).

---

## Technical Implementation

### Contract Reference Generator Class
The implementation uses a `ContractReferenceGenerator` class with the following key methods:

```python
class ContractReferenceGenerator:
    def __init__(self, dataset_path: str):
        self.dataset_path = Path(dataset_path)
        self.variable_mappings = {...}  # Predefined mappings
        self.functional_categories = {...}  # Contract categories
    
    def generate_all_references(self) -> List[Dict]:
        """Generate all 4 types of references for each contract."""
        
    def generate_type1_reference(self, code: str) -> str:
        """Generate exact match with comment/whitespace changes."""
        
    def generate_type2_reference(self, code: str) -> str:
        """Generate variable renaming reference."""
        
    def generate_type3_reference(self, code: str) -> str:
        """Generate structural modification reference."""
        
    def generate_type4_reference(self, code: str) -> str:
        """Generate functional similarity reference."""
```

### Variable Name Mappings
Predefined mappings ensure consistent renaming across Type 2 references:

```python
variable_mappings = {
    'owner': ['admin', 'manager', 'controller'],
    'value': ['amount', 'balance', 'quantity'],
    'user': ['account', 'address', 'recipient'],
    'token': ['coin', 'currency', 'asset'],
    'balance': ['amount', 'total', 'supply'],
    'address': ['account', 'wallet', 'user'],
    'amount': ['value', 'quantity', 'total'],
    'sender': ['from', 'caller', 'origin'],
    'recipient': ['to', 'destination', 'target'],
    'contract': ['agreement', 'protocol', 'system']
}
```

### Functional Similarity Matching
For Type 4 references, I match contracts by functionality:

```python
functional_categories = {
    'storage': ['Storage', 'DataStorage', 'ValueStorage'],
    'token': ['ERC20', 'ERC721', 'Token', 'Coin'],
    'proxy': ['Proxy', 'Delegate', 'Forwarder'],
    'access': ['Ownable', 'AccessControl', 'Roles'],
    'payment': ['Payment', 'Escrow', 'Splitter']
}
```

---

## Output Generation

### File Structure
Each generated reference creates two files:

1. **Reference .sol file**: `type{X}_reference_{contract_name}.sol`
   - Location: `experiments/types of code similarities/references/`
   - Contains the modified Solidity code
   - Used for human inspection and examples

2. **Test case metadata**: Stored in JSON format
   - Location: `experiments/types of code similarities/test_data/`
   - Contains reference code, candidate code, and metadata
   - Used by evaluation scripts

### JSON Structure
```json
{
  "test_id": "type1_reference_sample_000",
  "similarity_type": 1,
  "description": "Exact Match (Comments/Whitespace)",
  "reference_code": "// SPDX-License-Identifier: LGPL-3.0-only...",
  "candidate_code": "// SPDX-License-Identifier: MIT...",
  "original_contract": "sample_000.sol",
  "generation_timestamp": "2025-10-01T22:59:06.123456",
  "expected_score_range": "0.90-0.99"
}
```

---

## Quality Assurance

### Validation Steps
1. **Syntax Validation**: All generated references are valid Solidity code
2. **Compilation Check**: References compile without errors
3. **Functionality Preservation**: Core logic preserved where intended
4. **Similarity Verification**: Manual spot-checking of similarity levels

### Error Handling
- **Parse Errors**: Skip contracts that cannot be parsed
- **Generation Failures**: Log errors and continue with next contract
- **Invalid References**: Remove references that don't meet quality standards

---

## Statistical Properties

### Generated Dataset
- **Total test cases**: 1,778 (in evaluation JSON)
- **Type 1**: 846 automated candidates
- **Type 2**: 846 automated candidates
- **Type 3**: 45 manual candidates
- **Type 4**: 41 manual candidates

### Balanced Representation
- **Contract Types**: Balanced across Basic, Token, Complex, Advanced
- **Size Distribution**: References from contracts of various sizes
- **Complexity Levels**: Simple to complex contract variations

---

## Advantages of This Methodology

### Academic Rigor
- **Systematic Approach**: Controlled, reproducible methodology
- **Predictable Results**: Expected score ranges for each type
- **Meaningful Analysis**: Can explain why metrics perform as they do
- **Comprehensive Coverage**: Tests all aspects of similarity detection

### Practical Benefits
- **Real-World Relevance**: Uses actual smart contracts from production codebases
- **Scalable**: Can generate references for any number of contracts
- **Extensible**: Easy to add new similarity types
- **Reproducible**: Same inputs always produce same outputs

### Evaluation Strengths
- **Controlled Variables**: Only similarity type varies, everything else controlled
- **Clear Interpretation**: Each type has clear expected behavior
- **Metric Comparison**: Can compare how different metrics handle same variations
- **Performance Analysis**: Can analyze metric strengths and weaknesses

---

## Limitations and Considerations

### Potential Limitations
1. Automated transformations (Types 1 & 2) emphasise specific forms of similarity.
2. Manual curation limits the total number of Type 3/4 pairs but ensures correctness.
3. Dataset snapshot reflects a specific DISL download (998 contracts).

### Mitigation Strategies
1. Base everything on production-grade Solidity sources.
2. Provide source code for every candidate/reference pair to allow inspection.
3. Supply scripts so additional pairs can be generated if the dataset changes.

---

## Conclusion

Systematic reference generation provides a foundation for evaluating the CodeBLEU extension for Solidity. Benefits of controlled variations:

1. **Metric Behavior Analysis**: Understand why each metric scores as it does
2. **Fair Comparison**: Test all metrics on same controlled variations
3. **Implementation Validation**: Verify Solidity extensions work correctly
4. **Evidence-Based Analysis**: Support claims with systematic testing

The methodology produces meaningful, interpretable evaluation results.

---

**Key Files:**
- `contract_reference_generator.py`: automated generation for Types 1 & 2
- `candidates/`: candidate Solidity snippets organized by type
- `test_data/evaluation_test_cases.json`: metadata for all comparisons
- `codebleu_evaluation.py`: evaluation script consuming the metadata
