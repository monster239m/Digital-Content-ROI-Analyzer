# Digital Content ROI Analyzer

A reproducible R project that simulates a 500-post content dataset, runs statistical analysis, and publishes the results to a static, browser-based dashboard.

## What this project does

The project generates a synthetic publishing dataset, cleans and enriches it, performs hypothesis tests and regression analysis, detects outliers, and exports dashboard-ready tables, charts, and a business memo. The latest generated outputs are already written to `web/assets/` and can be opened directly in a browser.

## Highlights

- 500 synthetic blog posts with topic, format, timing, and engagement fields.
- 5% of `shares` intentionally set to missing and imputed by topic median.
- Two extreme viral outliers injected into `views` for robustness testing.
- Interactive Plotly scatter chart plus static charts and summary tables.
- Executive-ready memo generated at `web/assets/tables/business_memo.txt`.

### Latest summary metrics

| Metric | Value |
|---|---:|
| Posts analyzed | 500 |
| Missing shares injected | 25 |
| Welch t-test p-value | 0.3843 |
| ANOVA p-value | 0.4991 |
| Regression R-squared | 0.0353 |
| Image effect p-value | 0.1623 |
| IQR outliers detected | 26 |

## Quick Start

### Windows

1. Double-click `run_dashboard.bat`.
2. The script runs `r/Digital_Content_ROI_Analyzer.R`.
3. Open `web/index.html` if it does not launch automatically.

### Manual run

```bash
Rscript r/Digital_Content_ROI_Analyzer.R
```

Then open `web/index.html` in your browser.

## Project Structure

```text
.
├── r/
│   └── Digital_Content_ROI_Analyzer.R
├── web/
│   ├── index.html
│   └── assets/
│       ├── data.js
│       ├── summary.json
│       ├── interactive/
│       ├── plots/
│       └── tables/
├── run_dashboard.bat
└── project_report_phd.md
```

## Outputs

The R script exports the following artifacts:

- `web/assets/summary.json` for dashboard metrics.
- `web/assets/data.js` for offline browser loading.
- `web/assets/plots/` for static visualizations.
- `web/assets/interactive/scatter_interactive.html` for the Plotly chart.
- `web/assets/tables/` for cleaned data, summary tables, model coefficients, and the business memo.

## Analysis Workflow

1. Generate the synthetic dataset.
2. Inject missing values and outliers.
3. Impute missing `shares` values and compute engagement score.
4. Build topic/type summary tables.
5. Run Welch t-test, ANOVA, and linear regression.
6. Compare full-data and trimmed outlier benchmarks.
7. Export charts, tables, and dashboard assets.

## Key Findings

- How-to and News posts do not show a statistically significant difference in engagement at the 5% level.
- Average views do not differ significantly across Tech, Health, and Finance in this sample.
- The regression explains only a small share of variance in views, which suggests simple predictors are not enough on their own.
- Viral outliers materially affect averages, so trimmed benchmarks are more stable for planning.

## Reproducibility Notes

- The script sets a fixed seed for repeatable results.
- Required R packages are installed automatically into the user library if missing.
- The project is built around synthetic data, so it does not expose private or production traffic data.

## Recommended Viewing

For the best experience, open `web/index.html` after the script finishes. The dashboard combines summary cards, static charts, an interactive Plotly scatter plot, and the generated business memo in one place.
