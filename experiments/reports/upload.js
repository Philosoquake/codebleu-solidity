/**
 * CodeBLEU File Upload Handler
 * 
 * This JavaScript file handles file uploads, drag and drop functionality,
 * and communicates with the backend API for CodeBLEU comparison.
 */

class CodeBLEUUpload {
    constructor() {
        this.candidateFile = null;
        this.referenceFile = null;
        this.currentResult = null;
        this.init();
    }

    init() {
        this.setupEventListeners();
        this.setupDragAndDrop();
    }

    setupEventListeners() {
        // File input change events
        document.getElementById('candidateFile').addEventListener('change', (e) => {
            this.handleFileSelect(e.target.files[0], 'candidate');
        });

        document.getElementById('referenceFile').addEventListener('change', (e) => {
            this.handleFileSelect(e.target.files[0], 'reference');
        });

        // Button events
        document.getElementById('compareBtn').addEventListener('click', () => {
            this.compareFiles();
        });

        document.getElementById('clearBtn').addEventListener('click', () => {
            this.clearFiles();
        });

        document.getElementById('viewDetailsBtn').addEventListener('click', () => {
            this.viewDetails();
        });

        document.getElementById('exportBtn').addEventListener('click', () => {
            this.exportResult();
        });

        document.getElementById('newComparisonBtn').addEventListener('click', () => {
            this.newComparison();
        });
    }

    setupDragAndDrop() {
        const candidateArea = document.getElementById('candidateArea');
        const referenceArea = document.getElementById('referenceArea');

        // Candidate area drag and drop
        candidateArea.addEventListener('dragover', (e) => {
            e.preventDefault();
            candidateArea.classList.add('dragover');
        });

        candidateArea.addEventListener('dragleave', () => {
            candidateArea.classList.remove('dragover');
        });

        candidateArea.addEventListener('drop', (e) => {
            e.preventDefault();
            candidateArea.classList.remove('dragover');
            const files = e.dataTransfer.files;
            if (files.length > 0) {
                this.handleFileSelect(files[0], 'candidate');
            }
        });

        // Reference area drag and drop
        referenceArea.addEventListener('dragover', (e) => {
            e.preventDefault();
            referenceArea.classList.add('dragover');
        });

        referenceArea.addEventListener('dragleave', () => {
            referenceArea.classList.remove('dragover');
        });

        referenceArea.addEventListener('drop', (e) => {
            e.preventDefault();
            referenceArea.classList.remove('dragover');
            const files = e.dataTransfer.files;
            if (files.length > 0) {
                this.handleFileSelect(files[0], 'reference');
            }
        });
    }

    async handleFileSelect(file, type) {
        if (!file) return;

        // Validate file type
        if (!file.name.endsWith('.sol')) {
            this.showError(`${type} file must be a .sol file`);
            return;
        }

        // Validate file size (max 1MB)
        if (file.size > 1024 * 1024) {
            this.showError(`${type} file is too large. Maximum size is 1MB.`);
            return;
        }

        try {
            const content = await this.readFileContent(file);
            
            // Basic Solidity validation
            if (!this.isValidSolidity(content)) {
                this.showError(`${type} file doesn't appear to be a valid Solidity contract`);
                return;
            }

            // Store file information
            if (type === 'candidate') {
                this.candidateFile = { file, content };
                this.updateFileInfo('candidate', file.name, file.size);
                document.getElementById('candidateArea').classList.add('uploaded');
            } else {
                this.referenceFile = { file, content };
                this.updateFileInfo('reference', file.name, file.size);
                document.getElementById('referenceArea').classList.add('uploaded');
            }

            this.updateCompareButton();
            this.hideError();

        } catch (error) {
            this.showError(`Error reading ${type} file: ${error.message}`);
        }
    }

    readFileContent(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = (e) => resolve(e.target.result);
            reader.onerror = (e) => reject(new Error('Failed to read file'));
            reader.readAsText(file);
        });
    }

    isValidSolidity(content) {
        if (!content || typeof content !== 'string') {
            return false;
        }

        content = content.trim();
        if (content.length < 10) {
            return false;
        }

        // Check for basic Solidity keywords
        const solidityKeywords = ['contract', 'function', 'public', 'private', 'internal', 'external', 'view', 'pure'];
        const contentLower = content.toLowerCase();

        // Must contain at least one contract keyword
        if (!solidityKeywords.some(keyword => contentLower.includes(keyword))) {
            return false;
        }

        // Must contain opening and closing braces (basic structure)
        if ((content.match(/{/g) || []).length === 0 || (content.match(/}/g) || []).length === 0) {
            return false;
        }

        return true;
    }

    updateFileInfo(type, fileName, fileSize) {
        const infoElement = document.getElementById(`${type}Info`);
        const sizeKB = (fileSize / 1024).toFixed(1);
        
        infoElement.innerHTML = `
            <div class="file-name">${fileName}</div>
            <div class="file-size">${sizeKB} KB</div>
        `;
        infoElement.style.display = 'block';
    }

    updateCompareButton() {
        const compareBtn = document.getElementById('compareBtn');
        if (this.candidateFile && this.referenceFile) {
            compareBtn.disabled = false;
            compareBtn.textContent = '🔍 Compare Contracts';
        } else {
            compareBtn.disabled = true;
            compareBtn.textContent = '🔍 Compare Contracts';
        }
    }

    async compareFiles() {
        if (!this.candidateFile || !this.referenceFile) {
            this.showError('Please select both candidate and reference files');
            return;
        }

        const compareBtn = document.getElementById('compareBtn');
        compareBtn.disabled = true;
        compareBtn.innerHTML = '<div class="spinner"></div> Comparing...';

        try {
            const response = await fetch('/api/upload', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    candidate_file: this.candidateFile.content,
                    reference_file: this.referenceFile.content,
                    candidate_filename: this.candidateFile.file.name,
                    reference_filename: this.referenceFile.file.name
                })
            });

            if (!response.ok) {
                const errorData = await response.json();
                throw new Error(errorData.error || 'Failed to compare files');
            }

            const result = await response.json();
            this.currentResult = result;
            this.displayResults(result);
            this.showSuccess('Files compared successfully!');

        } catch (error) {
            this.showError(`Comparison failed: ${error.message}`);
        } finally {
            compareBtn.disabled = false;
            compareBtn.textContent = '🔍 Compare Contracts';
        }
    }

    displayResults(result) {
        const resultSection = document.getElementById('resultSection');
        const scoreGrid = document.getElementById('scoreGrid');
        const resultStatus = document.getElementById('resultStatus');
        const fileComparisonSection = document.getElementById('fileComparisonSection');

        // Get validation data
        const validation = result.test_contract_validation || {};
        const codebleuScore = validation.codebleu_score || 0;
        const status = validation.validation_status || 'Unknown';
        const metadata = result.metadata || {};
        const isCached = metadata.cached || false;

        // Update status badge with cache indicator
        const statusText = status.split(' - ')[0];
        const cacheIndicator = isCached ? ' (Cached)' : '';
        resultStatus.textContent = statusText + cacheIndicator;
        resultStatus.className = `status-badge ${this.getStatusClass(status)}`;

        // Create score cards
        scoreGrid.innerHTML = `
            <div class="score-card">
                <div class="score-value">${codebleuScore.toFixed(4)}</div>
                <div class="score-label">CodeBLEU Score</div>
            </div>
            ${this.renderDetailedScores(validation)}
        `;

        // Display file contents for comparison
        this.displayFileComparison(result);

        // Show cache information if applicable
        if (isCached) {
            this.showCacheInfo(metadata);
        }

        // Show result section
        resultSection.classList.add('show');
        resultSection.scrollIntoView({ behavior: 'smooth' });
    }

    showCacheInfo(metadata) {
        const cacheInfo = document.createElement('div');
        cacheInfo.className = 'success';
        cacheInfo.style.marginTop = '15px';
        cacheInfo.innerHTML = `
            <strong>📋 Cached Result</strong><br>
            This comparison was previously processed and cached for faster retrieval.<br>
            <small>Cache Hash: ${metadata.cache_hash || 'N/A'} | Timestamp: ${metadata.timestamp || 'N/A'}</small>
        `;
        
        const resultSection = document.getElementById('resultSection');
        const scoreGrid = document.getElementById('scoreGrid');
        scoreGrid.parentNode.insertBefore(cacheInfo, scoreGrid.nextSibling);
    }

    displayFileComparison(result) {
        const fileComparisonSection = document.getElementById('fileComparisonSection');
        const candidateContent = document.getElementById('candidateContent');
        const referenceContent = document.getElementById('referenceContent');

        // Get file contents from the result
        const files = result.files || {};
        const testContract = files.test_contract || this.candidateFile?.content || 'No content available';
        const referenceContracts = files.reference_contracts || {};
        
        // Get the first reference contract content
        const firstRefKey = Object.keys(referenceContracts)[0];
        const firstRefContent = referenceContracts[firstRefKey] || this.referenceFile?.content || 'No content available';

        // Display the contents
        candidateContent.textContent = testContract;
        referenceContent.textContent = firstRefContent;

        // Show the file comparison section
        fileComparisonSection.style.display = 'block';
    }

    renderDetailedScores(validation) {
        if (!validation.ngram_match) return '';

        return `
            <div class="score-card">
                <div class="score-value">${(validation.ngram_match || 0).toFixed(4)}</div>
                <div class="score-label">N-gram Match</div>
            </div>
            <div class="score-card">
                <div class="score-value">${(validation.weighted_ngram || 0).toFixed(4)}</div>
                <div class="score-label">Weighted N-gram</div>
            </div>
            <div class="score-card">
                <div class="score-value">${(validation.syntax_match || 0).toFixed(4)}</div>
                <div class="score-label">Syntax Match</div>
            </div>
            <div class="score-card">
                <div class="score-value">${(validation.dataflow_match || 0).toFixed(4)}</div>
                <div class="score-label">Dataflow Match</div>
            </div>
        `;
    }

    getStatusClass(status) {
        if (status.includes('EXCELLENT')) return 'status-excellent';
        if (status.includes('GOOD')) return 'status-good';
        if (status.includes('POOR')) return 'status-poor';
        return 'status-fair';
    }

    viewDetails() {
        if (!this.currentResult) {
            this.showError('No result to view');
            return;
        }

        const details = JSON.stringify(this.currentResult, null, 2);
        const modal = this.createModal('Comparison Details', `<pre>${this.escapeHtml(details)}</pre>`);
        document.body.appendChild(modal);
    }

    exportResult() {
        if (!this.currentResult) {
            this.showError('No result to export');
            return;
        }

        const dataStr = JSON.stringify(this.currentResult, null, 2);
        const dataBlob = new Blob([dataStr], { type: 'application/json' });
        const url = URL.createObjectURL(dataBlob);

        const link = document.createElement('a');
        link.href = url;
        link.download = `codebleu_comparison_${new Date().toISOString().split('T')[0]}.json`;
        link.click();

        URL.revokeObjectURL(url);
        this.showSuccess('Result exported successfully!');
    }

    newComparison() {
        this.clearFiles();
        document.getElementById('resultSection').classList.remove('show');
        document.getElementById('fileComparisonSection').style.display = 'none';
        
        // Clear any cache info that might have been displayed
        const cacheInfo = document.querySelector('.success');
        if (cacheInfo && cacheInfo.innerHTML.includes('Cached Result')) {
            cacheInfo.remove();
        }
        
        this.currentResult = null;
    }

    clearFiles() {
        // Clear file inputs
        document.getElementById('candidateFile').value = '';
        document.getElementById('referenceFile').value = '';

        // Clear stored files
        this.candidateFile = null;
        this.referenceFile = null;

        // Clear UI
        document.getElementById('candidateInfo').style.display = 'none';
        document.getElementById('referenceInfo').style.display = 'none';
        document.getElementById('candidateArea').classList.remove('uploaded');
        document.getElementById('referenceArea').classList.remove('uploaded');

        // Update button state
        this.updateCompareButton();
        this.hideError();
    }

    showError(message) {
        this.hideError();
        const errorDiv = document.createElement('div');
        errorDiv.className = 'error';
        errorDiv.textContent = message;
        document.querySelector('.upload-section').appendChild(errorDiv);
    }

    showSuccess(message) {
        this.hideSuccess();
        const successDiv = document.createElement('div');
        successDiv.className = 'success';
        successDiv.textContent = message;
        document.querySelector('.upload-section').appendChild(successDiv);
    }

    hideError() {
        const errorDiv = document.querySelector('.error');
        if (errorDiv) {
            errorDiv.remove();
        }
    }

    hideSuccess() {
        const successDiv = document.querySelector('.success');
        if (successDiv) {
            successDiv.remove();
        }
    }

    createModal(title, content) {
        const modal = document.createElement('div');
        modal.className = 'modal';
        modal.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            display: flex;
            justify-content: center;
            align-items: center;
            z-index: 1000;
        `;
        
        modal.innerHTML = `
            <div style="
                background: white;
                border-radius: 15px;
                max-width: 80%;
                max-height: 80%;
                overflow: auto;
                box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            ">
                <div style="
                    padding: 20px;
                    border-bottom: 1px solid #e0e0e0;
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                ">
                    <h2 style="color: #333; margin: 0;">${title}</h2>
                    <span style="
                        font-size: 1.5em;
                        cursor: pointer;
                        color: #666;
                    " onclick="this.parentElement.parentElement.parentElement.remove()">&times;</span>
                </div>
                <div style="padding: 20px;">
                    ${content}
                </div>
            </div>
        `;
        
        return modal;
    }

    escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }
}

// Initialize upload handler when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    window.uploadHandler = new CodeBLEUUpload();
});

// Export for use in other scripts
if (typeof module !== 'undefined' && module.exports) {
    module.exports = CodeBLEUUpload;
} 