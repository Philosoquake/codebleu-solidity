# Changelog

## Create dataset

### Added
- Solidity language support to CodeBLEU framework
- Enhanced dataflow matching with intermediate variable elimination
- Improved syntax matching with canonical structure representation
- Comprehensive testing framework with web dashboard
- AI-based contract classification system

### Changed
- Updated CodeBLEU parser to handle Solidity-specific constructs
- Enhanced DFG extraction for better dataflow analysis
- Improved structural normalization for equivalent code variants

### Technical Details
- Added Solidity keywords file (`codebleu-main/codebleu/keywords/solidity.txt`)
- Enhanced `dataflow_match.py` with semantic equivalence detection
- Updated `syntax_match.py` with canonical structure representation
- Implemented comprehensive validation system in `experiments/` directory

## Organize dataset

1. Created organize_samples.py script to categorize Solidity samples by complexity and purpose.
2. Organized samples into 4 categories: basic contracts, token contracts, complex contracts, and advanced contracts.
3. Script copies files to organized_dataset directory with proper folder structure.
4. Generated README.md explaining each category and usage for CodeBLEU evaluation.
5. Categories help evaluate different contract types against appropriate references.
6. Basic contracts folder contains simple contracts with minimal complexity (sample_000.sol, sample_001.sol, sample_009.sol).
7. Token contracts folder contains ERC20/ERC721 implementations (sample_007.sol, sample_008.sol).
8. Complex contracts folder contains medium complexity contracts with multiple features (sample_003.sol, sample_004.sol, sample_006.sol).
9. Advanced contracts folder contains high complexity contracts with libraries and patterns (sample_002.sol, sample_005.sol).

## Validation dataset

1. Create a validation_dataset directory to store the validation dataset.
2. Create a solidity test_basic_contract.sol file to test the basic contract validator.

## Prerequisites

1. Add solidity as part of supported languages in codebleu-main/codebleu/__main__.py:

```python
parser.add_argument(
        "--lang",
        type=str,
        required=True,
        choices=["java", "js", "c_sharp", "php", "go", "python", "ruby", "rust", "solidity"],
    )
```

2. Add solidity as part of supported languages in codebleu-main/codebleu/utils.py:

```python
AVAILABLE_LANGS = [
    "java",
    "javascript",
    "c_sharp",
    "php",
    "c",
    "cpp",
    "python",
    "go",
    "ruby",
    "rust",
    "solidity",
]  # keywords available
```

## BLEU

1. Add keywords of solidity 0.6+ to the codebleu keywords file under codebleu-main/codebleu/keywords/solidity.txt

## Testing a basic contract

1. Create a basic_contract_validator.py file to test a basic contract against the validation dataset.
2. The dataset contract validator does 2 validations:
    - Test contract against the validation dataset.
    - Test contract against the other contracts in the validation dataset. So it tests all the contracts that were considered simple for example and were downloaded from the DISL dataset.

## Results visualization system

1. Created results_manager.py to manage validation results with timestamps and metadata.
2. Implemented automatic result saving with unique IDs and ISO timestamps for all validations.
3. Created results/ directory to store JSON result files organized by validation type and timestamp.
4. Generated reports/ directory containing HTML reports and interactive dashboard components.
5. Built web_server.py to serve HTML dashboard and provide API endpoints for results access.
6. Created dashboard.html with modern UI design featuring gradient backgrounds and responsive layout.
7. Implemented dashboard.js with interactive filtering, search, and real-time updates every 30 seconds.
8. Added demo_workflow.py script to demonstrate complete workflow from validation to dashboard viewing.
9. Created README_RESULTS.md with comprehensive documentation for the visualization system.
10. Integrated results_manager.py into basic_contract_validator.py for automatic result saving.
11. Added export functionality to download individual results or entire datasets as JSON files.
12. Implemented API endpoints (/api/results, /results/) for programmatic access to validation data.
13. Created sample data generation feature for testing dashboard functionality.
14. Added auto-refresh capabilities and browser auto-opening for seamless user experience.

## File comparison and storage enhancements

1. Enhanced results_manager.py to store complete file contents (test contracts and reference contracts) in each validation result.
2. Updated basic_contract_validator.py to collect and pass file contents during validation process.
3. Added "View Files" button to dashboard result cards for side-by-side file comparison.
4. Implemented file comparison modal in dashboard.html with responsive grid layout for viewing contracts.
5. Created viewFiles() function in dashboard.js to display test contract vs reference contracts.
6. Added showReferenceContract() function to handle multiple reference contracts with tabbed interface.
7. Implemented escapeHtml() function for safe display of Solidity code in browser.
8. Enhanced dashboard CSS with file comparison styles including code panels, headers, and scrollable content.
9. Updated validation process to store reference contract filenames and contents for transparency.
10. Added comparison information panel showing validation type, score, status, and reference count.
11. Implemented support for multiple reference contracts with individual viewing buttons.
12. Fixed dashboard JavaScript to properly load results from /api/results endpoint with error handling.
13. Added debugging and console logging to troubleshoot data loading issues.
14. Removed unused functions and cleaned up dashboard code for better maintainability.
