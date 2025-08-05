/**
 * CodeBLEU Results Dashboard
 *
 * This JavaScript file provides interactive functionality for viewing
 * validation results in real-time with filtering and visualization.
 */

class CodeBLEUDashboard {
  constructor() {
    console.log("CodeBLEUDashboard constructor called");
    this.results = [];
    this.currentFilters = {
      type: "",
      status: "",
      dateRange: "",
    };
    this.charts = {};
    console.log("Dashboard constructor completed");
  }

  async init() {
    await this.loadResults();
    this.setupEventListeners();
    this.renderDashboard();
    this.setupAutoRefresh();
  }

  async loadResults() {
    try {
      console.log("Loading results from API...");
      // Try to fetch from the API endpoint
      const response = await fetch("/api/results");
      console.log("API response status:", response.status);

      if (response.ok) {
        this.results = await response.json();
        console.log(
          `Loaded ${this.results.length} results from API:`,
          this.results
        );
        
        // Debug: Check for new contract type fields
        if (this.results.length > 0) {
          const firstResult = this.results[0];
          console.log("First result metadata:", firstResult.metadata);
          console.log("Contract type:", firstResult.metadata?.contract_type);
          console.log("Test contract type:", firstResult.metadata?.test_contract_display_name);
          console.log("Reference contract type:", firstResult.metadata?.reference_contract_display_name);
        }
      } else {
        console.error(
          "API endpoint failed:",
          response.status,
          response.statusText
        );
        this.results = [];
      }
    } catch (error) {
      console.error("Error loading results from API:", error);
      this.results = [];
    }

    // Update the results count display
    this.updateResultsCount();
  }

  setupEventListeners() {
    // Filter event listeners
    document.getElementById("typeFilter")?.addEventListener("change", (e) => {
      this.currentFilters.type = e.target.value;
      this.applyFilters();
    });

    document.getElementById("statusFilter")?.addEventListener("change", (e) => {
      this.currentFilters.status = e.target.value;
      this.applyFilters();
    });

    document.getElementById("dateFilter")?.addEventListener("change", (e) => {
      this.currentFilters.dateRange = e.target.value;
      this.applyFilters();
    });

    // Search functionality
    document.getElementById("searchInput")?.addEventListener("input", (e) => {
      this.searchResults(e.target.value);
    });

    // Export functionality
    document.getElementById("exportBtn")?.addEventListener("click", () => {
      this.exportResults();
    });

    // Refresh button
    document.getElementById("refreshBtn")?.addEventListener("click", () => {
      this.refreshResults();
    });
  }

  applyFilters() {
    const filteredResults = this.results.filter((result) => {
      const metadata = result.metadata || {};
      const validation = result.test_contract_validation || {};

      // Type filter - now uses the new contract_type field
      if (this.currentFilters.type) {
        const contractType = metadata.contract_type || "unknown";
        if (contractType !== this.currentFilters.type) {
          return false;
        }
      }

      // Status filter
      if (this.currentFilters.status) {
        const status = validation.validation_status || "";
        if (!status.includes(this.currentFilters.status)) {
          return false;
        }
      }

      // Date range filter
      if (this.currentFilters.dateRange) {
        const resultDate = new Date(metadata.timestamp || "");
        const filterDate = new Date(this.currentFilters.dateRange);
        if (resultDate < filterDate) {
          return false;
        }
      }

      return true;
    });

    this.renderResults(filteredResults);
    this.updateStatistics(filteredResults);
  }

  searchResults(query) {
    if (!query.trim()) {
      this.applyFilters();
      return;
    }

    const searchResults = this.results.filter((result) => {
      const metadata = result.metadata || {};
      const validation = result.test_contract_validation || {};

      const searchText = [
        metadata.validation_type || "",
        metadata.result_id || "",
        validation.validation_status || "",
        JSON.stringify(validation),
      ]
        .join(" ")
        .toLowerCase();

      return searchText.includes(query.toLowerCase());
    });

    this.renderResults(searchResults);
    this.updateStatistics(searchResults);
  }

  renderDashboard() {
    console.log("Rendering dashboard with results:", this.results);
    this.updateStatistics(this.results);
    this.renderResults(this.results);
    this.createCharts();
    this.updateResultsCount();
  }

  updateStatistics(results) {
    const total = results.length;
    const typeCounts = {};
    const statusCounts = {};
    const avgScore =
      results.length > 0
        ? results.reduce((sum, r) => {
            const score =
              r.test_contract_validation?.codebleu_score ||
              r.test_contract_validation?.basic_pattern_score ||
              0;
            return sum + score;
          }, 0) / results.length
        : 0;

    results.forEach((result) => {
      const contractType = result.metadata?.contract_type || "unknown";
      const status =
        result.test_contract_validation?.validation_status || "Unknown";

      typeCounts[contractType] = (typeCounts[contractType] || 0) + 1;
      statusCounts[status.split()[0]] =
        (statusCounts[status.split()[0]] || 0) + 1;
    });

    // Update statistics display
    this.updateStatElement("totalValidations", total);
    this.updateStatElement("avgScore", avgScore.toFixed(4));
    this.updateStatElement("basicContracts", typeCounts.basic_contracts || 0);
    this.updateStatElement("tokenContracts", typeCounts.token_contracts || 0);
    this.updateStatElement("complexContracts", typeCounts.complex_contracts || 0);
    this.updateStatElement("advancedContracts", typeCounts.advanced_contracts || 0);
  }

  updateStatElement(elementId, value) {
    const element = document.getElementById(elementId);
    if (element) {
      element.textContent = value;
    }
  }

  renderResults(results) {
    console.log("Rendering results:", results.length, "items");
    const container = document.getElementById("resultsContainer");
    if (!container) {
      console.error("Results container not found");
      return;
    }

    container.innerHTML = "";

    if (results.length === 0) {
      container.innerHTML =
        '<div class="no-results">No results found matching the current filters.</div>';
      return;
    }

    results.forEach((result) => {
      const resultElement = this.createResultElement(result);
      container.appendChild(resultElement);
    });
  }

  createResultElement(result) {
    const metadata = result.metadata || {};
    const validation = result.test_contract_validation || {};

    const score =
      validation.codebleu_score || validation.basic_pattern_score || 0;
    const status = validation.validation_status || "Unknown";
    const statusClass = this.getStatusClass(status);
    
    // Get contract type information
    const contractType = metadata.contract_type || "unknown";
    const testType = metadata.test_contract_display_name || "Unknown";
    const refType = metadata.reference_contract_display_name || "Unknown";
    const confidence = metadata.classification_confidence || 0;
    const fileInfo = this.extractFileNames(metadata.validation_type);

    const resultDiv = document.createElement("div");
    resultDiv.className = "result-card";
    resultDiv.setAttribute("data-type", contractType);
    resultDiv.setAttribute("data-status", status.split()[0]);

    resultDiv.innerHTML = `
            <div class="result-header">
                <div>
                    <div class="result-title">${(
                      metadata.validation_type || "unknown"
                    )
                      .replace("_", " ")
                      .toUpperCase()} Validation</div>
                    <div class="result-meta">ID: ${
                      metadata.result_id || "N/A"
                    } | ${metadata.timestamp || "Unknown"}</div>
                    <div class="file-info">
                        <div>📄 Candidate: ${fileInfo.candidate} <span class="contract-type-badge">${testType}</span></div>
                        <div>📋 Reference: ${fileInfo.reference} <span class="contract-type-badge">${refType}</span></div>
                        ${confidence > 0.5 ? `<div class="classification-confidence">🤖 AI Classification Confidence: ${(confidence * 100).toFixed(1)}%</div>` : ''}
                    </div>
                </div>
                <span class="status-badge ${statusClass}">${
      status.split()[0]
    }</span>
            </div>
            <div class="result-content">
                <div class="score-grid">
                    <div class="score-card">
                        <div class="score-value">${score.toFixed(4)}</div>
                        <div class="score-label">CodeBLEU Score</div>
                    </div>
                    ${this.renderDetailedScores(validation)}
                </div>
                <div class="result-actions">
                    <button onclick="dashboard.viewDetails('${
                      metadata.result_id
                    }')" class="btn btn-primary">View Details</button>
                    <button onclick="dashboard.viewFiles('${
                      metadata.result_id
                    }')" class="btn btn-secondary">View Files</button>
                    <button onclick="dashboard.exportResult('${
                      metadata.result_id
                    }')" class="btn btn-secondary">Export</button>
                    <button onclick="dashboard.deleteResult('${
                      metadata.result_id
                    }')" class="btn btn-danger"> Delete</button>
                </div>
            </div>
        `;

    return resultDiv;
  }

  renderDetailedScores(validation) {
    if (!validation.ngram_match) return "";

    return `
            <div class="score-card">
                <div class="score-value">${(
                  validation.ngram_match || 0
                ).toFixed(4)}</div>
                <div class="score-label">N-gram Match</div>
            </div>
            <div class="score-card">
                <div class="score-value">${(
                  validation.weighted_ngram || 0
                ).toFixed(4)}</div>
                <div class="score-label">Weighted N-gram</div>
            </div>
            <div class="score-card">
                <div class="score-value">${(
                  validation.syntax_match || 0
                ).toFixed(4)}</div>
                <div class="score-label">Syntax Match</div>
            </div>
            <div class="score-card">
                <div class="score-value">${(
                  validation.dataflow_match || 0
                ).toFixed(4)}</div>
                <div class="score-label">Dataflow Match</div>
            </div>
        `;
  }

  getStatusClass(status) {
    if (status.includes("EXCELLENT")) return "status-excellent";
    if (status.includes("GOOD")) return "status-good";
    if (status.includes("POOR")) return "status-poor";
    return "status-fair";
  }

  createCharts() {
    // Create charts using Chart.js or similar library
    this.createScoreDistributionChart();
    this.createTimelineChart();
  }

  createScoreDistributionChart() {
    const ctx = document.getElementById("scoreDistributionChart");
    if (!ctx) return;

    const scores = this.results.map(
      (r) =>
        r.test_contract_validation?.codebleu_score ||
        r.test_contract_validation?.basic_pattern_score ||
        0
    );

    // Simple histogram
    const buckets = [0, 0.2, 0.4, 0.6, 0.8, 1.0];
    const distribution = buckets.map((bucket, i) => {
      const nextBucket = buckets[i + 1] || 1.0;
      return scores.filter((score) => score >= bucket && score < nextBucket)
        .length;
    });

    // Create chart (simplified - in real implementation use Chart.js)
    ctx.innerHTML = this.createSimpleChart(distribution, buckets);
  }

  createTimelineChart() {
    const ctx = document.getElementById("timelineChart");
    if (!ctx) return;

    const timelineData = this.results
      .map((r) => ({
        date: new Date(r.metadata?.timestamp || Date.now()),
        score:
          r.test_contract_validation?.codebleu_score ||
          r.test_contract_validation?.basic_pattern_score ||
          0,
      }))
      .sort((a, b) => a.date - b.date);

    // Create timeline visualization
    ctx.innerHTML = this.createTimelineVisualization(timelineData);
  }

  createSimpleChart(data, labels) {
    const maxValue = Math.max(...data);
    return `
            <div class="chart-container">
                ${data
                  .map(
                    (value, i) => `
                    <div class="chart-bar">
                        <div class="bar" style="height: ${
                          (value / maxValue) * 100
                        }%"></div>
                        <div class="bar-label">${labels[i]}</div>
                    </div>
                `
                  )
                  .join("")}
            </div>
        `;
  }

  createTimelineVisualization(data) {
    if (data.length === 0) return "<p>No timeline data available</p>";

    const scores = data.map((d) => d.score);
    const avgScore = scores.reduce((a, b) => a + b, 0) / scores.length;

    return `
            <div class="timeline-container">
                <div class="timeline-header">
                    <h3>Score Timeline</h3>
                    <p>Average Score: ${avgScore.toFixed(4)}</p>
                </div>
                <div class="timeline-chart">
                    ${data
                      .map(
                        (point, i) => `
                        <div class="timeline-point" style="left: ${
                          (i / (data.length - 1)) * 100
                        }%">
                            <div class="point" style="background-color: ${this.getScoreColor(
                              point.score
                            )}"></div>
                            <div class="point-label">${point.score.toFixed(
                              3
                            )}</div>
                        </div>
                    `
                      )
                      .join("")}
                </div>
            </div>
        `;
  }

  getScoreColor(score) {
    if (score >= 0.8) return "#28a745";
    if (score >= 0.6) return "#17a2b8";
    if (score >= 0.4) return "#ffc107";
    return "#dc3545";
  }

  viewDetails(resultId) {
    const result = this.results.find((r) => r.metadata?.result_id === resultId);
    if (!result) {
      alert("Result not found");
      return;
    }

    const details = JSON.stringify(result, null, 2);
    const modal = this.createModal("Result Details", `<pre>${details}</pre>`);
    document.body.appendChild(modal);
  }

  viewFiles(resultId) {
    const result = this.results.find((r) => r.metadata?.result_id === resultId);
    if (!result) {
      alert("Result not found");
      return;
    }

    const files = result.files || {};
    const testContract =
      files.test_contract || "No test contract content available";
    const referenceContracts = files.reference_contracts || {};

    const metadata = result.metadata || {};
    const validation = result.test_contract_validation || {};

    let fileComparisonHTML = `
        <div class="comparison-info">
            <h4>Validation Information</h4>
            <p><strong>Validation Type:</strong> ${
              metadata.validation_type || "Unknown"
            }</p>
            <p><strong>Test Contract Score:</strong> ${
              validation.codebleu_score || validation.basic_pattern_score || 0
            }</p>
            <p><strong>Status:</strong> ${
              validation.validation_status || "Unknown"
            }</p>
            <p><strong>Reference Contracts:</strong> ${
              Object.keys(referenceContracts).length
            }</p>
        </div>
        <div class="file-comparison">
            <div class="file-panel">
                <div class="file-header">Test Contract</div>
                <div class="file-content">${this.escapeHtml(testContract)}</div>
            </div>
    `;

    if (Object.keys(referenceContracts).length > 0) {
      // Show first reference contract
      const firstRefKey = Object.keys(referenceContracts)[0];
      const firstRefContent = referenceContracts[firstRefKey];
      fileComparisonHTML += `
          <div class="file-panel">
              <div class="file-header">Reference Contract: ${firstRefKey}</div>
              <div class="file-content">${this.escapeHtml(
                firstRefContent
              )}</div>
          </div>
      `;
    } else {
      fileComparisonHTML += `
          <div class="file-panel">
              <div class="file-header">No Reference Contracts</div>
              <div class="file-content">No reference contracts were used in this validation.</div>
          </div>
      `;
    }

    fileComparisonHTML += "</div>";

    // Add tabs for multiple reference contracts if they exist
    if (Object.keys(referenceContracts).length > 1) {
      fileComparisonHTML += `
          <div style="margin-top: 20px;">
              <h4>Additional Reference Contracts:</h4>
              <div style="display: flex; gap: 10px; flex-wrap: wrap;">
      `;

      Object.keys(referenceContracts).forEach((refKey, index) => {
        if (index > 0) {
          // Skip first one as it's already shown
          fileComparisonHTML += `
              <button onclick="dashboard.showReferenceContract('${resultId}', '${refKey}')" 
                      class="btn btn-secondary" style="font-size: 12px;">
                  ${refKey}
              </button>
          `;
        }
      });

      fileComparisonHTML += "</div></div>";
    }

    const modal = this.createModal("File Comparison", fileComparisonHTML);
    document.body.appendChild(modal);
  }

  showReferenceContract(resultId, refKey) {
    const result = this.results.find((r) => r.metadata?.result_id === resultId);
    if (!result || !result.files?.reference_contracts) {
      alert("Reference contract not found");
      return;
    }

    const refContent =
      result.files.reference_contracts[refKey] || "Content not available";
    const modal = this.createModal(
      `Reference Contract: ${refKey}`,
      `
        <div class="file-panel">
            <div class="file-header">Reference Contract: ${refKey}</div>
            <div class="file-content">${this.escapeHtml(refContent)}</div>
        </div>
    `
    );
    document.body.appendChild(modal);
  }

  escapeHtml(text) {
    const div = document.createElement("div");
    div.textContent = text;
    return div.innerHTML;
  }

  exportResult(resultId) {
    const result = this.results.find((r) => r.metadata?.result_id === resultId);
    if (!result) {
      alert("Result not found");
      return;
    }

    const dataStr = JSON.stringify(result, null, 2);
    const dataBlob = new Blob([dataStr], { type: "application/json" });
    const url = URL.createObjectURL(dataBlob);

    const link = document.createElement("a");
    link.href = url;
    link.download = `codebleu_result_${resultId}.json`;
    link.click();

    URL.revokeObjectURL(url);
  }

  async deleteResult(resultId) {
    const result = this.results.find((r) => r.metadata?.result_id === resultId);
    if (!result) {
      alert("Result not found");
      return;
    }

    // Show confirmation dialog
    const validationType = result.metadata?.validation_type || "Unknown";
    const confirmed = confirm(`Are you sure you want to delete the validation result for "${validationType}"?\n\nThis action cannot be undone.`);
    
    if (!confirmed) {
      return;
    }

    try {
      // Send delete request to backend
      const response = await fetch(`/api/delete/${resultId}`, {
        method: 'DELETE',
        headers: {
          'Content-Type': 'application/json'
        }
      });

      if (response.ok) {
        // Remove from local results array
        this.results = this.results.filter(r => r.metadata?.result_id !== resultId);
        
        // Re-render the dashboard
        this.renderDashboard();
        
        // Show success message
        this.showNotification(`Validation result "${validationType}" has been deleted successfully.`, 'success');
      } else {
        const errorData = await response.json();
        throw new Error(errorData.error || 'Failed to delete result');
      }
    } catch (error) {
      console.error('Error deleting result:', error);
      this.showNotification(`Failed to delete result: ${error.message}`, 'error');
    }
  }

  showNotification(message, type = 'info') {
    // Create notification element
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.style.cssText = `
      position: fixed;
      top: 20px;
      right: 20px;
      padding: 15px 20px;
      border-radius: 8px;
      color: white;
      font-weight: 600;
      z-index: 1000;
      max-width: 400px;
      box-shadow: 0 4px 12px rgba(0,0,0,0.15);
      animation: slideIn 0.3s ease-out;
    `;
    
    // Set background color based on type
    if (type === 'success') {
      notification.style.background = '#28a745';
    } else if (type === 'error') {
      notification.style.background = '#dc3545';
    } else {
      notification.style.background = '#17a2b8';
    }
    
    notification.textContent = message;
    
    // Add to page
    document.body.appendChild(notification);
    
    // Remove after 5 seconds
    setTimeout(() => {
      if (notification.parentNode) {
        notification.style.animation = 'slideOut 0.3s ease-in';
        setTimeout(() => {
          if (notification.parentNode) {
            notification.parentNode.removeChild(notification);
          }
        }, 300);
      }
    }, 5000);
  }

  exportResults() {
    const dataStr = JSON.stringify(this.results, null, 2);
    const dataBlob = new Blob([dataStr], { type: "application/json" });
    const url = URL.createObjectURL(dataBlob);

    const link = document.createElement("a");
    link.href = url;
    link.download = `codebleu_results_${
      new Date().toISOString().split("T")[0]
    }.json`;
    link.click();

    URL.revokeObjectURL(url);
  }

  async refreshResults() {
    await this.loadResults();
    this.renderDashboard();
  }

  setupAutoRefresh() {
    // Auto-refresh every 30 seconds
    setInterval(() => {
      this.refreshResults();
    }, 30000);
  }

  createModal(title, content) {
    const modal = document.createElement("div");
    modal.className = "modal";
    modal.innerHTML = `
            <div class="modal-content">
                <div class="modal-header">
                    <h2>${title}</h2>
                    <span class="close" onclick="this.parentElement.parentElement.parentElement.remove()">&times;</span>
                </div>
                <div class="modal-body">
                    ${content}
                </div>
            </div>
        `;
    return modal;
  }

  updateResultsCount() {
    const countElement = document.getElementById("resultsCount");
    if (countElement) {
      countElement.textContent = this.results.length;
    }
    console.log(`Updated results count: ${this.results.length}`);
  }

  extractFileNames(validationType) {
    if (!validationType) {
      return { candidate: "Unknown", reference: "Unknown" };
    }
    
    // Handle different validation type formats
    if (validationType.includes("_VS_")) {
      const parts = validationType.split("_VS_");
      if (parts.length === 2) {
        let candidate = parts[0];
        let reference = parts[1];
        
        // Remove "test_" prefix if present
        if (candidate.startsWith("test_")) {
          candidate = candidate.substring(5);
        }
        if (reference.startsWith("test_")) {
          reference = reference.substring(5);
        }
        
        // Remove file extensions
        candidate = candidate.replace(/\.sol$/, "");
        reference = reference.replace(/\.sol$/, "");
        
        return { candidate, reference };
      }
    }
    
    // Fallback
    return { candidate: "Unknown", reference: "Unknown" };
  }
}

// Initialize dashboard when DOM is loaded
document.addEventListener("DOMContentLoaded", () => {
  console.log("DOM loaded, initializing dashboard...");
  window.dashboard = new CodeBLEUDashboard();
  console.log("Dashboard initialized:", window.dashboard);
  window.dashboard.init();
});

// Export for use in other scripts
if (typeof module !== "undefined" && module.exports) {
  module.exports = CodeBLEUDashboard;
}
 