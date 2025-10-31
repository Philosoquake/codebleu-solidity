# Evaluation Charts

This folder contains publication-ready visualizations that illustrate how the Solidity-aware CodeBLEU extension behaves across different weighting strategies and in comparison with text-oriented metrics.

##  Directory Structure

```
evaluation_charts/
├── weight_comparison/      # Weight sensitivity analysis charts
└── metric_comparison/      # CodeBLEU vs traditional metrics charts
```

---

##  Weight Comparison Charts

**Location:** `weight_comparison/`

These charts analyze how different weight configurations (α, β, γ, δ) affect CodeBLEU scores:

### **Charts Available:**

1. **`weight_comparison_line_chart.pdf/png`**
   - Line plot for all clone types plus the weighted average.
   - Highlights how each configuration shifts emphasis between lexical and structural channels.

2. **`weight_average_line_chart.pdf/png`**
   - Weighted average CodeBLEU score across the seven configurations.
   - Mirrors the analysis presented in the original CodeBLEU paper for easy comparison.

3. **`weight_comparison_bar_chart.pdf/png`**
   - Grouped bar chart alternative to the line plot.

4. **`weight_comparison_heatmap.pdf/png`**
   - Dense matrix view showing the full score grid.

5. **`weight_comparison_tradeoff.pdf/png`**
   - Dual-axis view emphasising the inverse behaviour of Type 2 vs Type 3 scores.

### **Key Findings (final evaluation - 686 pairs):**
- **Configuration [1]** `(0.40, 0.40, 0.10, 0.10)` delivers the highest weighted average (0.905) and favours Type 2 renaming cases (0.873).
- **Configuration [4]** `(0.25, 0.25, 0.25, 0.25)` yields 0.890 weighted average and keeps each clone type within a narrow performance band, making it the recommended default.
- **Configuration [7]** `(0.10, 0.10, 0.40, 0.40)` scores 0.876 weighted average yet gives the strongest response on Type 3 structural edits (0.809).

### **Takeaway:**
Equal weights remain a defensible baseline because they give up only ~1.5 percentage points against the most favourable configuration while staying neutral across clone types.

---

##  Metric Comparison Charts

**Location:** `metric_comparison/`

These charts compare CodeBLEU against traditional text-based metrics (BLEU, ROUGE-4, METEOR):

### **Charts Available:**

1. **`metric_comparison_bar_chart.pdf/png`**
   - Grouped bars for CodeBLEU, BLEU, ROUGE-4, and METEOR across clone types.
   - Annotated with precise values.

2. **`metric_comparison_line_chart.pdf/png`**
   - Lines highlighting where each metric diverges, especially on harder clone types.

3. **`metric_comparison_heatmap.pdf/png`**
   - Compact overview comparing all metrics.

4. **`metric_comparison_degradation.pdf/png`**
   - Normalised drop from Type 1 through Type 4 to illustrate graceful vs catastrophic behaviour.

### **Key Findings (final evaluation - 686 pairs):**
- **Type 1:** All metrics perform well (CodeBLEU 1.000, ROUGE-4 0.998, METEOR 0.998, BLEU 0.993).
- **Type 2:** METEOR leads (0.939); ROUGE-4 lags (0.635) because of identifier sensitivity.
- **Type 3:** CodeBLEU scores 0.770—highest among the metrics—thanks to structural matching. Text metrics penalise benign refactorings.
- **Type 4:** CodeBLEU holds 0.656, whereas ROUGE-4 collapses to 0.151 and BLEU drops to 0.420, underscoring the importance of syntax and data-flow channels.

### **Why CodeBLEU Stands Out:**
1. **Graceful degradation:** approximately 34% decline from Type 1 to Type 4 versus an 85% collapse for ROUGE-4.
2. **Structural awareness:** AST normalisation recognises refactoring scenarios (Type 3).
3. **Semantic depth:** Data-flow analysis captures functional equivalence (Type 4).
4. **Consistency:** Balanced behaviour across clone types, unlike text-only metrics.

---

##  Format Details

- **Resolution:** 300 DPI (publication quality)
- **Formats:** PDF (vector) + PNG (raster)
- **Size:** PDF files are ~25-35 KB, PNG files are ~150-330 KB
- **Colors:** Consistent color scheme across all charts
- **Fonts:** Embedded fonts for cross-platform compatibility





