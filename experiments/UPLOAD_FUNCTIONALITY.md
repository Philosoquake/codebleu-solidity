# CodeBLEU File Upload Functionality

This document describes the new file upload functionality added to the CodeBLEU web application for comparing Solidity smart contracts.

## Overview

The file upload feature allows users to upload two Solidity contracts (.sol files) and compare them using CodeBLEU metrics. This extends the existing dashboard functionality without removing any current features.

## Features

### 1. File Upload Interface
- **Dual Upload Areas**: Separate upload areas for candidate and reference contracts
- **Drag & Drop Support**: Users can drag and drop .sol files directly onto the upload areas
- **File Validation**: Automatic validation of file type, size, and Solidity syntax
- **Visual Feedback**: Clear visual indicators for uploaded files and validation status

### 2. File Processing
- **Backend API**: New `/api/upload` endpoint for processing uploaded files
- **CodeBLEU Integration**: Uses the same validation logic as existing hardcoded contracts
- **Error Handling**: Comprehensive error handling for invalid files, processing failures, etc.
- **Result Caching**: Results are cached to avoid reprocessing identical file pairs

### 3. Results Display
- **Score Cards**: Visual display of CodeBLEU scores and individual metrics
- **Status Indicators**: Color-coded status badges (Excellent, Good, Fair, Poor)
- **Detailed View**: Modal popup with complete comparison details
- **Export Functionality**: Download results as JSON files

## File Structure

```
experiments/
├── reports/
│   ├── dashboard.html          # Updated dashboard with navigation
│   ├── dashboard.js            # Existing dashboard functionality
│   ├── upload.html             # New upload interface
│   └── upload.js               # Upload functionality
├── run_validation.py           # Updated with file upload API
└── test_upload.py              # Test script for upload functionality
```

## API Endpoints

### POST /api/upload
Processes uploaded Solidity files for CodeBLEU comparison.

**Request Body:**
```json
{
    "candidate_file": "string (Solidity contract content)",
    "reference_file": "string (Solidity contract content)",
    "candidate_filename": "string (optional, default: candidate.sol)",
    "reference_filename": "string (optional, default: reference.sol)"
}
```

**Response:**
```json
{
    "metadata": {
        "timestamp": "ISO timestamp",
        "validation_type": "string",
        "result_id": "string",
        "cache_hash": "string",
        "cached": false
    },
    "test_contract_validation": {
        "codebleu_score": 0.0,
        "ngram_match": 0.0,
        "weighted_ngram": 0.0,
        "syntax_match": 0.0,
        "dataflow_match": 0.0,
        "validation_status": "string"
    },
    "files": {
        "test_contract": "string",
        "reference_contracts": {
            "filename.sol": "string"
        }
    },
    "diff": "string",
    "score_explanation": "string"
}
```

## Usage Instructions

### 1. Starting the Server
```bash
cd experiments
python run_validation.py --server
```

### 2. Accessing the Upload Interface
- Navigate to `http://localhost:8000/reports/upload.html`
- Or use the navigation links from the dashboard

### 3. Uploading Files
1. **Choose Files**: Click "Choose File" buttons or drag and drop .sol files
2. **Validation**: Files are automatically validated for:
   - File type (.sol extension)
   - File size (max 1MB)
   - Basic Solidity syntax
3. **Compare**: Click "Compare Contracts" when both files are uploaded
4. **View Results**: Results are displayed with scores and detailed metrics

### 4. File Requirements
- **Format**: Must be .sol files
- **Size**: Maximum 1MB per file
- **Content**: Must contain valid Solidity contract syntax
- **Keywords**: Must contain at least one Solidity keyword (contract, function, etc.)

## Error Handling

### Frontend Validation
- File type validation (must be .sol)
- File size validation (max 1MB)
- Basic Solidity syntax validation
- Clear error messages for each validation failure

### Backend Validation
- Content validation (must be valid Solidity)
- Required field validation
- Processing error handling
- Detailed error responses

### Common Error Messages
- "File must be a .sol file"
- "File is too large. Maximum size is 1MB"
- "File doesn't appear to be a valid Solidity contract"
- "Both candidate and reference files are required"

## Testing

### Manual Testing
1. Start the server: `python run_validation.py --server`
2. Open `http://localhost:8000/reports/upload.html`
3. Upload test files and verify results

### Automated Testing
```bash
cd experiments
python test_upload.py
```

The test script validates:
- Successful file upload and processing
- Error handling for invalid uploads
- API response format and content

## Integration with Existing Features

### Dashboard Integration
- Navigation links between dashboard and upload interface
- Consistent styling and user experience
- Same result format as existing validations

### Caching System
- Upload results are cached using the same system as existing validations
- Cache keys based on file content hash
- Prevents reprocessing identical file pairs

### Result Storage
- Results are saved to the same `results/` directory
- Compatible with existing dashboard display
- Export functionality works with uploaded results

## Security Considerations

### File Upload Security
- File type validation (only .sol files)
- File size limits (1MB maximum)
- Content validation (must be valid Solidity)
- No file system access beyond validation

### API Security
- JSON input validation
- Error message sanitization
- CORS headers for web access
- No sensitive data exposure

## Future Enhancements

### Potential Improvements
1. **Batch Processing**: Upload multiple file pairs at once
2. **Advanced Validation**: More sophisticated Solidity syntax checking
3. **Progress Indicators**: Real-time upload and processing progress
4. **File Templates**: Pre-built contract templates for testing
5. **Result Comparison**: Compare multiple upload results side-by-side

### Technical Improvements
1. **WebSocket Support**: Real-time progress updates
2. **File Compression**: Support for larger files with compression
3. **Advanced Caching**: Redis-based caching for better performance
4. **Authentication**: User authentication for result management

## Troubleshooting

### Common Issues

1. **Server Not Starting**
   - Check if port 8000 is available
   - Verify Python dependencies are installed
   - Check console for error messages

2. **File Upload Fails**
   - Verify file is .sol format
   - Check file size (max 1MB)
   - Ensure file contains valid Solidity code

3. **Comparison Fails**
   - Check server logs for detailed error messages
   - Verify CodeBLEU dependencies are properly installed
   - Ensure both files are uploaded before comparison

4. **Results Not Displaying**
   - Check browser console for JavaScript errors
   - Verify API endpoint is responding correctly
   - Check network connectivity

### Debug Mode
Enable debug logging by adding `--debug` flag when starting the server:
```bash
python run_validation.py --server --debug
```

## Support

For issues or questions about the file upload functionality:
1. Check the troubleshooting section above
2. Review server logs for error messages
3. Test with the provided test script
4. Verify file format and content requirements 