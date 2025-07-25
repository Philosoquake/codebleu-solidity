# Bachelor Thesis Validation Guide
## "Extending CodeBLEU for Solidity Smart Contracts"

### 🎯 Overview

This guide provides comprehensive instructions for validating your CodeBLEU improvements across all contract types and scenarios for your bachelor thesis.

---

## 📋 Step-by-Step Validation Process

### **Step 1: Create Extended Validation Dataset**

```bash
# Create comprehensive test cases
python extend_validation_dataset.py
```

This creates **12 new test files**:
- **Syntax-focused**: `syntax_inheritance.sol`, `syntax_events.sol` (with references)
- **Dataflow-focused**: `dataflow_complex.sol`, `dataflow_state.sol` (with references)  
- **Token contracts**: `token_erc20.sol` (with reference)
- **Complex contracts**: `complex_multicontract.sol` (with reference)

### **Step 2: Run Comprehensive Validation**

```bash
# Run all validations with web dashboard
python run_validation.py --server

# Or run validations only
python run_validation.py
```

### **Step 3: Analyze Results**

The system will now test against **ALL dataset categories**:

#### **Dataset Coverage:**
- ✅ **basic_contracts/** (4 files): Simple contracts
- ✅ **advanced_contracts/** (2 files): Complex libraries and patterns  
- ✅ **complex_contracts/** (3 files): Multi-contract interactions
- ✅ **token_contracts/** (2 files): ERC20/ERC721 implementations
- ✅ **section_3_tests/** (2 files): AST and DataFlow specific tests

#### **Validation Scenarios:**
- ✅ **Basic Contract Testing**: `test_basic_contract.sol` vs all dataset categories
- ✅ **AST Testing**: `ast_hyp.sol` vs `ast_ref.sol`
- ✅ **DataFlow Testing**: `df_hyp_*.sol` vs `df_ref.sol`
- ✅ **Syntax Testing**: New inheritance and event pattern tests
- ✅ **DataFlow Testing**: New complex dataflow and state management tests
- ✅ **Token Testing**: ERC20 token implementations
- ✅ **Complex Testing**: Multi-contract library patterns

---

## 📊 Expected Results Analysis

### **Total Validations: ~25-30 scenarios**

#### **Basic Contract Validations (13 scenarios):**
- `test_basic_contract.sol` vs 4 basic contracts
- `test_basic_contract.sol` vs 2 advanced contracts  
- `test_basic_contract.sol` vs 3 complex contracts
- `test_basic_contract.sol` vs 2 token contracts
- `test_basic_contract.sol` vs 2 section_3_tests

#### **AST Validations (1 scenario):**
- `ast_hyp.sol` vs `ast_ref.sol`

#### **DataFlow Validations (3 scenarios):**
- `df_hyp_bad.sol` vs `df_ref.sol`
- `df_hyp_good.sol` vs `df_ref.sol`
- `df_hyp.sol` vs `df_ref.sol`

#### **New Comprehensive Tests (8 scenarios):**
- **Syntax Tests (2)**: Inheritance patterns, event patterns
- **DataFlow Tests (2)**: Complex calculations, state management
- **Token Tests (1)**: ERC20 implementations
- **Complex Tests (1)**: Multi-contract patterns

---

## 🔍 Key Metrics to Analyze

### **1. Syntax Match Improvements**
**Focus Areas:**
- **Inheritance Patterns**: `syntax_inheritance.sol` vs `syntax_inheritance_ref.sol`
- **Event Patterns**: `syntax_events.sol` vs `syntax_events_ref.sol`
- **Contract Structure**: Different naming but same structure

**Expected Improvements:**
- Better recognition of equivalent syntactic constructs
- Reduced sensitivity to identifier names
- Improved handling of inheritance and events

### **2. DataFlow Match Improvements**
**Focus Areas:**
- **Complex Calculations**: `dataflow_complex.sol` vs `dataflow_complex_ref.sol`
- **State Management**: `dataflow_state.sol` vs `dataflow_state_ref.sol`
- **Intermediate Variables**: `df_hyp_good.sol` vs `df_ref.sol`

**Expected Improvements:**
- Better intermediate variable elimination
- Semantic equivalence recognition
- Improved handling of complex data dependencies

### **3. Cross-Category Performance**
**Focus Areas:**
- **Basic vs Advanced**: How well basic contracts match advanced patterns
- **Basic vs Complex**: Multi-contract interaction recognition
- **Basic vs Token**: ERC20 pattern recognition

**Expected Insights:**
- Performance across different contract complexities
- Pattern recognition capabilities
- Robustness of improvements

---

## 📈 Results Interpretation

### **Success Criteria for Your Thesis:**

#### **1. Syntax Match Improvements**
- **Target**: +10-20% improvement in syntax matching
- **Evidence**: Higher scores for equivalent syntactic constructs
- **Metrics**: Compare `syntax_*` test results

#### **2. DataFlow Match Improvements**  
- **Target**: +15-25% improvement in dataflow matching
- **Evidence**: Better recognition of semantically equivalent dataflows
- **Metrics**: Compare `dataflow_*` and `df_*` test results

#### **3. Overall CodeBLEU Improvements**
- **Target**: +10-15% improvement in overall scores
- **Evidence**: Better performance across all contract types
- **Metrics**: Compare total CodeBLEU scores

#### **4. Consistency Across Categories**
- **Target**: Similar improvement patterns across all contract types
- **Evidence**: Robust improvements regardless of contract complexity
- **Metrics**: Compare performance across dataset categories

---

## 🎯 Thesis Validation Checklist

### **Before Running:**
- [ ] Extended validation dataset created (`python extend_validation_dataset.py`)
- [ ] All dataset categories available (basic, advanced, complex, token, section_3)
- [ ] CodeBLEU improvements implemented in `codebleu-main/`

### **During Validation:**
- [ ] Run comprehensive validation (`python run_validation.py`)
- [ ] Check web dashboard for results
- [ ] Verify all ~25-30 scenarios completed
- [ ] Note any errors or unexpected results

### **After Validation:**
- [ ] Analyze syntax match improvements
- [ ] Analyze dataflow match improvements  
- [ ] Compare performance across contract categories
- [ ] Document findings for thesis
- [ ] Generate performance summary

---

## 📊 Performance Analysis Commands

### **Check Validation Counts:**
```bash
# Count total validations
ls results/ | grep "pair_" | wc -l

# Count by category
ls results/ | grep "basic_contracts" | wc -l
ls results/ | grep "advanced_contracts" | wc -l
ls results/ | grep "complex_contracts" | wc -l
ls results/ | grep "token_contracts" | wc -l
```

### **Analyze Specific Test Types:**
```bash
# Syntax tests
ls results/ | grep "syntax_"

# Dataflow tests  
ls results/ | grep "dataflow_"

# Token tests
ls results/ | grep "token_"
```

### **Web Dashboard Analysis:**
1. Open `http://localhost:8000/reports/dashboard.html`
2. Filter by test type to analyze specific scenarios
3. Compare scores across different contract categories
4. Export results for thesis documentation

---

## 🎉 Expected Outcomes

### **For Your Thesis:**
1. **Comprehensive Validation**: Testing across all contract types
2. **Quantified Improvements**: Specific percentage improvements in syntax and dataflow matching
3. **Robust Analysis**: Performance consistency across different contract complexities
4. **Professional Results**: Clean, documented validation process

### **Key Findings to Document:**
- **Syntax Match**: How well your improvements handle equivalent syntactic constructs
- **DataFlow Match**: Effectiveness of intermediate variable elimination and semantic matching
- **Cross-Category Performance**: Consistency of improvements across contract types
- **Overall Impact**: Total CodeBLEU score improvements

### **Thesis Contribution:**
- **Extended CodeBLEU**: Successfully improved Solidity support
- **Comprehensive Evaluation**: Thorough testing methodology
- **Quantified Results**: Measurable improvements in code similarity metrics
- **Professional Implementation**: Production-ready validation system

---

## 🚀 Next Steps

1. **Run the validation**: `python run_validation.py --server`
2. **Analyze results**: Use web dashboard and exported data
3. **Document findings**: Create thesis sections on methodology and results
4. **Present improvements**: Quantify and explain your CodeBLEU enhancements

**Good luck with your bachelor thesis! 🎓** 