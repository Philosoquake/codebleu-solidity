# CodeBLEU Results Management

This directory contains the results management system for CodeBLEU validation results.

## File Structure

```
experiments/
├── basic_contract_validator.py    # Main validation script
├── web_server.py                  # Web dashboard server
├── demo_workflow.py               # Complete workflow demo
├── results/                       # JSON result files
├── reports/                       # HTML reports and dashboard
└── README_RESULTS.md             # This file
```

## Quick Start

1. **Run validation:**

   ```bash
   python basic_contract_validator.py
   ```

2. **View results via web server:**

   ```bash
   python web_server.py
   ```

   Then open: <http://localhost:8000/reports/dashboard.html>

3. **Or run the complete demo:**

   ```bash
   python demo_workflow.py
   ```

## Results Format

Each validation result is saved as a JSON file with the following structure:

```json
{
  "metadata": {
    "timestamp": "2025-06-19T20:35:51.123456",
    "validation_type": "basic_contract_ref_0",
    "result_id": "555b7528",
    "filename": "basic_contract_ref_0_20250619_203551_555b7528.json"
  },
  "test_contract_validation": {
    "codebleu_score": 0.0284,
    "ngram_match": 0.0846,
    "weighted_ngram": 0.0291,
    "syntax_match": 0.0,
    "dataflow_match": 0.0,
    "validation_status": "POOR - Doesn't follow basic contract patterns"
  },
  "files": {
    "test_contract": "...",
    "reference_contracts": {
      "reference_contract_0.sol": "..."
    }
  }
}
```

## Web Dashboard Features

The web dashboard provides:

- **Real-time results viewing**
- **Filtering by validation type and status**
- **Interactive charts and statistics**
- **API access to results data**
- **Automatic refresh every 30 seconds**

## API Endpoints

- `GET /api/results` - Get all results as JSON
- `GET /results/` - List all result files
- `GET /reports/dashboard.html` - Main dashboard

## Troubleshooting

### Common Issues

1. **No results found:**
   - Ensure `basic_contract_validator.py` has been run
   - Check that the `results/` directory exists and contains JSON files

2. **Web server won't start:**
   - Check if port 8000 is already in use
   - Ensure all required files are in the correct locations

3. **Dashboard shows no data:**
   - Verify JSON files are properly formatted
   - Check browser console for JavaScript errors

### Debugging Steps

1. **Check file structure:**

   ```bash
   ls -la results/
   ls -la reports/
   ```

2. **Verify JSON format:**

   ```bash
   python -m json.tool results/latest_file.json
   ```

3. **Test web server manually:**

   ```bash
   python web_server.py
   ```

## Manual Result Analysis

You can also analyze results manually:

```python
import json
from pathlib import Path

# Load a specific result
with open("results/basic_contract_ref_0_20250619_203551_555b7528.json", "r") as f:
    result = json.load(f)

# Access validation data
validation = result["test_contract_validation"]
print(f"CodeBLEU Score: {validation['codebleu_score']}")
print(f"Status: {validation['validation_status']}")
```

## File Naming Convention

Result files follow this pattern:
`{validation_type}_{timestamp}_{unique_id}.json`

- `validation_type`: Type of validation (e.g., `basic_contract_ref_0`)
- `timestamp`: YYYYMMDD_HHMMSS format
- `unique_id`: 8-character unique identifier

## Integration

The system integrates with:

- **CodeBLEU evaluation engine**
- **Solidity contract validation**
- **Web-based visualization**
- **JSON-based data storage**

## Future Enhancements

Planned improvements:

- [ ] Export results to CSV/Excel
- [ ] Email notifications for new results
- [ ] Advanced filtering and search
- [ ] Result comparison tools
- [ ] Automated trend analysis
