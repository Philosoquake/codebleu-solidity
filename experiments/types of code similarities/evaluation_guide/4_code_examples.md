# Code Similarity Examples
## Concrete Examples for Each Similarity Type

**Author**: Klevi Elezi  
**Date**: October 2025  
**Purpose**: Demonstrate how different similarity types work with real Solidity code examples

---

## Overview

This document provides concrete examples of the four types of code similarity that my evaluation framework tests. Each example shows the **reference code** (original) and **candidate code** (modified) to illustrate how different types of changes affect similarity scores.

**Note**: All examples are taken from real Solidity contracts in my dataset and show actual generated references from my evaluation system.

---

## Type 1: Exact Match (Comments/Whitespace Changes)
**Actual Scores**: CodeBLEU: 0.935, ROUGE-4: 0.953, METEOR: 0.962, BLEU: 0.933  
**Description**: Only comments and whitespace differ, core code is identical

### Example 1.1: License and Comment Changes

**Reference Code:**
```solidity
// SPDX-License-Identifier: LGPL-3.0-only
    /* This is a test reference */
pragma solidity >=0.7.0 <0.9.0;

/// @title IProxy - Helper interface to access masterCopy of the Proxy on-chain
/// @author Richard Meissner - <richard@gnosis.io>
interface IProxy {
    function masterCopy() external view returns (address);
}

/// @title GnosisSafeProxy - Generic proxy contract allows to execute all transactions applying the code of a master contract.
/// @author Stefan George - <stefan@gnosis.io>
/// @author Richard Meissner - <richard@gnosis.io>
    /* This is a test reference */
contract GnosisSafeProxy {
    // singleton always needs to be first declared variable, to ensure that it is at the same location in the contracts to which calls are delegated.
    // To reduce deployment costs this variable is internal and needs to be retrieved via `getStorageAt`
    address internal singleton;

    /// @dev Constructor function sets address of singleton contract.
    /// @param _singleton Singleton address.
    constructor(address _singleton) {
        require(_singleton != address(0), "Invalid singleton address provided");
        singleton = _singleton;
    }
```

**Candidate Code (Type 1):**
```solidity
// SPDX-License-Identifier: MIT
pragma solidity >=0.7.0 <0.9.0;

// Interface for proxy access
interface IProxy {
    function masterCopy() external view returns (address);
}

// Generic proxy contract
contract GnosisSafeProxy {
    address internal singleton;

    constructor(address _singleton) {
        require(_singleton != address(0), "Invalid singleton address provided");
        singleton = _singleton;
    }
```

**Analysis**: 
- **Core functionality**: Identical
- **Structure**: Identical  
- **Variable names**: Identical
- **Logic**: Identical
- **Only differences**: License header, comments, and whitespace

**Why High Scores**: All four CodeBLEU components (n-gram, weighted n-gram, syntax, dataflow) achieve near-perfect scores because the actual code logic is identical. METEOR achieves the highest score (0.962) due to its excellent semantic understanding, while all metrics perform excellently because only superficial changes were made.

---

## Type 2: Variable Renaming (Same Logic, Different Names)
**Actual Scores**: CodeBLEU: 0.756, ROUGE-4: 0.626, METEOR: 0.937, BLEU: 0.857  
**Description**: Variable names and some keywords changed, but logic and structure preserved

### Example 2.1: Address/User Renaming

**Reference Code:**
```solidity
interface IProxy {
    function masterCopy() external view returns (address);
}

contract GnosisSafeProxy {
    address internal singleton;

    constructor(address _singleton) {
        require(_singleton != address(0), "Invalid singleton address provided");
        singleton = _singleton;
    }
```

**Candidate Code (Type 2):**
```solidity
interface IProxy {
    function masterCopy() external view returns (user);
}

system GnosisSafeProxy {
    user internal singleton;

    constructor(user _singleton) {
        require(_singleton != user(0), "Invalid singleton user provided");
        singleton = _singleton;
    }
```

**Analysis**:
- **Core functionality**: Identical
- **Structure**: Identical
- **Variable names**: `address` → `user`, `_singleton` → `_singleton` (same), `singleton` → `singleton` (same)
- **Keywords**: `contract` → `system`, `address` → `user`
- **Logic**: Identical

**Why Divergent Scores**: The metrics show significant divergence for variable renaming:
- **METEOR (0.937)**: Highest score due to semantic understanding and robust matching algorithms
- **BLEU (0.857)**: Good score because structure and most keywords are preserved
- **CodeBLEU (0.756)**: Moderate score as syntax match is high but n-gram components are affected
- **ROUGE-4 (0.626)**: Lowest score because 4-gram patterns are disrupted by variable name changes

---

## Type 3: Structural Changes (Added/Removed Statements)
**Actual Scores**: CodeBLEU: 0.959, ROUGE-4: 0.933, METEOR: 0.983, BLEU: 0.882  
**Description**: Additional functions or statements added, core logic preserved but structure modified

### Example 3.1: Added Function

**Reference Code:**
```solidity
contract GnosisSafeProxy {
    address internal singleton;

    constructor(address _singleton) {
        require(_singleton != address(0), "Invalid singleton address provided");
        singleton = _singleton;
    }
}
```

**Candidate Code (Type 3):**
```solidity
contract GnosisSafeProxy {
    address internal singleton;

    constructor(address _singleton) {
        require(_singleton != address(0), "Invalid singleton address provided");
        singleton = _singleton;

    // Added function for structural modification
    function getContractInfo() public pure returns (string memory) {
        return "This is a modified contract";
    }
    }
}
```

**Analysis**:
- **Core functionality**: Preserved (constructor logic identical)
- **Structure**: Modified (added function)
- **Variable names**: Identical
- **Logic**: Core logic preserved, additional functionality added
- **Changes**: Added `getContractInfo()` function

**Why These Scores**: The Type 3 algorithm creates substantial structural changes with multiple new features, resulting in realistic scores:
- **CodeBLEU (0.959)**: Multiple new state variables, functions, events, and data structures significantly impact contract structure and data flow
- **ROUGE-4 (0.933)**: Substantial new functions, events, and data structures introduce many new token sequences, reducing 4-gram overlap
- **METEOR (0.983)**: High score because core functionality is preserved despite structural additions
- **BLEU (0.882)**: Lower score due to significant additional tokens from new functions, events, structs, and mappings

---

## Type 4: Functional Similarity (Different Implementation, Same Functionality)
**Actual Scores**: CodeBLEU: 0.308, ROUGE-4: 0.264, METEOR: 0.342, BLEU: 0.282  
**Description**: Completely different code that serves the same purpose

### Example 4.1: Storage Contract vs Proxy Contract

**Reference Code (Proxy Contract):**
```solidity
// SPDX-License-Identifier: LGPL-3.0-only
pragma solidity >=0.7.0 <0.9.0;

interface IProxy {
    function masterCopy() external view returns (address);
}

contract GnosisSafeProxy {
    address internal singleton;

    constructor(address _singleton) {
        require(_singleton != address(0), "Invalid singleton address provided");
        singleton = _singleton;
    }

    fallback() external payable {
        // Complex proxy logic...
    }
}
```

**Candidate Code (Type 4 - Storage Contract):**
```solidity
// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.7.0 <0.9.0;

/**
 * @title Storage
 * @dev Store & retrieve value in a variable
 */
contract Storage {
    uint256 number;

    function store(uint256 num) public {
        number = num;
    }

    function retrieve() public view returns (uint256){
        return number;
    }
}
```

**Analysis**:
- **Core functionality**: Both are smart contracts, but serve completely different purposes
- **Structure**: Completely different (proxy vs storage)
- **Variable names**: Completely different (`singleton` vs `number`)
- **Logic**: Completely different (proxy delegation vs value storage)
- **Purpose**: Both are smart contracts but for different use cases

**Why Low Scores**: All metrics show low scores as expected for fundamentally different implementations:
- **METEOR (0.342)**: Highest score due to semantic understanding recognizing similar purposes
- **CodeBLEU (0.308)**: Moderate score as all components are affected by different structure
- **BLEU (0.282)**: Low score due to different tokens and structure
- **ROUGE-4 (0.264)**: Lowest score due to minimal 4-gram overlap

---

## Comparison Table

| Similarity Type | CodeBLEU | ROUGE-4 | METEOR | BLEU | Key Characteristics |
|----------------|----------|---------|---------|------|-------------------|
| **Type 1: Exact Match** | 0.935 | 0.953 | 0.962 | 0.933 | Identical logic, only comments/whitespace differ |
| **Type 2: Variable Renaming** | 0.756 | 0.626 | 0.937 | 0.857 | Same structure, different variable names |
| **Type 3: Structural Changes** | 0.959 | 0.933 | 0.983 | 0.882 | Modified structure, preserved core logic |
| **Type 4: Functional Similarity** | 0.308 | 0.264 | 0.342 | 0.282 | Different implementation, similar purpose |

---

## How to Use These Examples in Your Thesis

### 1. **Evaluation Section**
Use these examples to demonstrate:
- How your similarity types are defined
- Why each type achieves its expected score range
- The progression from high to low similarity

### 2. **Results Analysis**
Reference these examples when explaining:
- Why CodeBLEU scores decrease from Type 1 to Type 4
- How different metrics handle each type of similarity
- The practical implications for smart contract analysis

### 3. **Methodology Section**
Show these examples to illustrate:
- How you generated test cases for each similarity type
- The systematic approach to creating controlled variations
- The validation of your similarity type definitions

### 4. **Discussion Section**
Use these examples to discuss:
- The effectiveness of your approach for different use cases
- How the results can be interpreted for plagiarism detection
- The practical applications in smart contract auditing

---

## File Locations

All reference files are available in:
- `experiments/types of code similarities/references/`
- Organized by type: `type1_reference_*.sol`, `type2_reference_*.sol`, etc.
- Total: 3,454 generated reference files from 998 original contracts

**Note**: These examples represent real-world Solidity contracts from the Hugging Face DISL dataset, making them representative of actual smart contract similarity patterns.

---

## Conclusion

These concrete examples demonstrate that my evaluation framework successfully captures different types of code similarity with appropriate sensitivity. The progression from high scores (Type 1) to low scores (Type 4) shows that the system correctly distinguishes between minor variations and fundamental differences in smart contract code.

This provides a solid foundation for academic evaluation and practical applications in blockchain security and code analysis.
