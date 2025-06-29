# Adding Solidity Support to CodeBLEU

This guide provides a step-by-step process for adding Solidity support to the CodeBLEU metric. Solidity is a contract-oriented programming language for writing smart contracts on blockchain platforms such as Ethereum. Supporting Solidity in CodeBLEU enables the evaluation of code generation and translation systems for smart contract development.

---

## Key Aspects for Extending CodeBLEU

When extending CodeBLEU for Solidity, it is crucial to understand and adapt the following components. Each part below includes a clickable file reference to help you locate the relevant code:

### 1. Tokenization
- **Purpose:** Splits code into tokens (keywords, identifiers, operators, etc.) for comparison.
- **How it works:**
  - The main function [`calc_codebleu`](../codebleu-main/codebleu/codebleu.py) uses a `tokenizer` (defaults to `s.split()`).
  - For advanced tokenization, see [`remove_comments_and_docstrings`](../codebleu-main/codebleu/parser/utils.py) and related helpers.
- **Where to look:**
  - [`codebleu-main/codebleu/codebleu.py`](../codebleu-main/codebleu/codebleu.py) (search for `tokenizer`)
  - [`codebleu-main/codebleu/parser/utils.py`](../codebleu-main/codebleu/parser/utils.py) (functions for comment removal and token extraction)

### 2. Keywords
- **Purpose:** Assigns higher weights to language keywords during scoring.
- **How it works:**
  - Loads keywords from a file in [`keywords/`](../codebleu-main/codebleu/keywords/), e.g., `solidity.txt`.
  - Used in weighted n-gram matching in [`codebleu.py`](../codebleu-main/codebleu/codebleu.py).
- **Where to look:**
  - [`codebleu-main/codebleu/codebleu.py`](../codebleu-main/codebleu/codebleu.py) (search for `keywords_dir`)
  - [`codebleu-main/codebleu/keywords/`](../codebleu-main/codebleu/keywords/) (add `solidity.txt` here)

### 3. Language Support
- **Purpose:** Ensures CodeBLEU recognizes and processes Solidity as a supported language.
- **How it works:**
  - Supported languages are listed in [`AVAILABLE_LANGS`](../codebleu-main/codebleu/utils.py).
  - The language is checked and the correct resources are loaded in [`codebleu.py`](../codebleu-main/codebleu/codebleu.py).
- **Where to look:**
  - [`codebleu-main/codebleu/utils.py`](../codebleu-main/codebleu/utils.py) (search for `AVAILABLE_LANGS`)
  - [`codebleu-main/codebleu/codebleu.py`](../codebleu-main/codebleu/codebleu.py) (search for `lang`)

### 4. Syntax and Dataflow
- **Purpose:** Compares code structure (syntax) and data movement (dataflow) for deeper similarity.
- **How it works:**
  - Syntax: [`syntax_match.py`](../codebleu-main/codebleu/syntax_match.py) uses tree-sitter to parse code into ASTs and compare them.
  - Dataflow: [`dataflow_match.py`](../codebleu-main/codebleu/dataflow_match.py) and [`parser/DFG.py`](../codebleu-main/codebleu/parser/DFG.py) extract and compare dataflow graphs.
- **Where to look:**
  - [`codebleu-main/codebleu/syntax_match.py`](../codebleu-main/codebleu/syntax_match.py)
  - [`codebleu-main/codebleu/dataflow_match.py`](../codebleu-main/codebleu/dataflow_match.py)
  - [`codebleu-main/codebleu/parser/DFG.py`](../codebleu-main/codebleu/parser/DFG.py)

---

## 1. Tree-sitter Integration

- **Why?** Tree-sitter is used to parse code into Abstract Syntax Trees (ASTs) for syntax and data flow analysis. Each language requires its own grammar package.
- **How?**
  - Add `tree-sitter-solidity` as an optional dependency in `pyproject.toml` under `[project.optional-dependencies]`. This allows users to install Solidity support only if needed.
  - Update `codebleu/utils.py`:
    - Add "solidity" to the `AVAILABLE_LANGS` list so the language is recognized by the system.
    - Add a case for Solidity in the `get_tree_sitter_language` function:
      ```python
      elif lang == "solidity":
          import tree_sitter_solidity
          return Language(tree_sitter_solidity.language())
      ```
  - **Watch out:** Solidity's grammar may change with new compiler versions. Ensure the tree-sitter grammar is up to date.

## 2. Keyword File

- **Why?** The weighted n-gram BLEU metric uses language keywords to assign higher weights to important tokens. Each language needs a list of its reserved words.
- **How?**
  - Create `codebleu/keywords/solidity.txt` and populate it with Solidity keywords (e.g., `pragma`, `contract`, `function`, `event`, `modifier`, `address`, `uint`, etc.).
  - **Best practice:** Use the official Solidity documentation to ensure the keyword list is complete and up to date.

## 3. Data Flow Graph (DFG) Implementation

- **Why?** The data flow match metric requires extracting a Data Flow Graph from the code. Each language has unique constructs for variable assignment, control flow, and function definition.
- **How?**
  - In `codebleu/parser/DFG.py`, add a function `DFG_solidity` that extracts the DFG from Solidity ASTs. Use existing DFG functions for other languages as templates, but adapt for Solidity's unique features (e.g., contract state, events, modifiers).
  - Update `codebleu/parser/__init__.py` to export `DFG_solidity` so it can be used by the main codebase.
  - Add Solidity to the DFG function mapping in `dataflow_match.py` and `syntax_match.py` if needed, so the correct function is called for Solidity code.
  - **Watch out:** Solidity has unique constructs (e.g., contract inheritance, payable functions, events) that may require special handling in the DFG logic.

## 4. Testing

- **Why?** Testing ensures that Solidity support works as expected and that the metric produces meaningful results for Solidity code.
- **How?**
  - Add Solidity test cases to `tests/test_codebleu.py`. Include both simple and complex contract examples, and test all four sub-metrics (BLEU, weighted n-gram, syntax, data flow).
  - Example:
    ```python
    def test_solidity_codebleu():
        result = calc_codebleu([
            "contract Test { function add(uint a, uint b) public returns (uint) { return a + b; } }"
        ], [
            "contract Test { function sum(uint x, uint y) public returns (uint) { return x + y; } }"
        ], lang="solidity")
        assert "codebleu" in result
    ```
  - **Best practice:** Test with real-world contracts and edge cases (e.g., contracts with inheritance, modifiers, events).

## 5. Documentation

- **Why?** Documentation helps users and contributors understand how to use and extend Solidity support.
- **How?**
  - Update the README and API docs to mention Solidity support, including installation instructions and usage examples.
  - Document any Solidity-specific limitations or known issues.

## 6. CI/CD

- **Why?** Continuous Integration ensures that Solidity support is tested automatically with every change.
- **How?**
  - Update GitHub Actions workflows to install `tree-sitter-solidity` and run Solidity-specific tests.
  - Ensure that the CI environment has the necessary build tools for compiling tree-sitter grammars.

## Solidity Language Notes

- Solidity is statically typed and supports inheritance, libraries, and complex user-defined types.
- Pay attention to:
  - State variables vs. local variables
  - Function visibility and mutability (public, private, view, pure, payable)
  - Events and modifiers
  - Contract inheritance and interfaces
- The DFG logic may need to be more sophisticated than for simpler languages.

## Summary Table
| Step                | File(s) to Change/Create                | Details/Notes                                  |
|---------------------|-----------------------------------------|------------------------------------------------|
| Tree-sitter         | pyproject.toml, utils.py                | Add dependency, update parser logic            |
| Keywords            | keywords/solidity.txt                   | Use official docs for keywords                 |
| DFG                 | parser/DFG.py, parser/__init__.py       | Handle Solidity-specific constructs            |
| Tests               | tests/test_codebleu.py                  | Include real-world and edge case contracts     |
| Docs                | README.md, docs/                        | Add usage, limitations, and examples           |
| CI/CD               | .github/workflows/                      | Ensure Solidity tests run in CI                |

## Best Practices
- Keep Solidity grammar and keyword list up to date with the latest language version.
- Regularly test with contracts from open-source projects to ensure robustness.
- Document any Solidity-specific limitations or differences in metric behavior. 