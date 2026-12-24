# Zippto Night Owl – Data Analyst (Gen AI) Project
## Live Dashboard
[Open Zippto Night Owl Dashboard](https://zippto-night-owl-fnaxy6ugacknunhdajgrge.streamlit.app/)

## Business question
Are midnight-to-4 AM grocery orders making or losing money, and did free delivery change night-order behaviour?

## Final headline
- Clean delivered orders (all 16 weeks): **316,981**
- Delivered orders since launch: **173,726**
- Night-order share since launch: **16.89%**
- Night CM/order: **INR -21.52**
- Day CM/order: **INR 97.17**
- Lowest city night CM/order: **Hyderabad (INR -52.14)**
- Free-delivery night orders per assigned user: **0.7467** vs control **0.6501**; lift **14.85%**.

## Tools
Python, Pandas, NumPy, SciPy, Matplotlib, Jupyter Notebook, SQL (MySQL 8), Streamlit, Plotly, GitHub.

## Repository structure
- `data/raw/`: original ZIP archive and supporting dimension/cost files (unaltered). The notebook/pipeline extracts `orders.csv` from the ZIP when needed.
- `data/processed/`: compressed cleaned dataset (`.csv.gz`), quality audit, answer table and analysis outputs
- `notebooks/Zippto_Night_Owl_Analysis.ipynb`: end-to-end analysis notebook
- `notebooks/analysis_pipeline.py`: reproducible cleaning pipeline
- `sql/Zippto_Business_Questions.sql`: SQL queries for all 12 questions and experiment metrics
- `app.py`: interactive Streamlit dashboard
- `reports/`: final report and one-page CFO memo

## Run locally
1. Install Python 3.10+.
2. Create a virtual environment (optional but recommended).
3. Run `pip install -r requirements.txt`.
4. From the repository root, run `python notebooks/analysis_pipeline.py` if you want to reproduce the cleaning outputs.
5. Open `notebooks/Zippto_Night_Owl_Analysis.ipynb` in Jupyter and run all cells.
6. Run the dashboard with `streamlit run app.py`. The app reads the compressed cleaned CSV directly.

## Data cleaning decisions
1. Deduplicate on `order_id` (3,702 extra rows removed). Duplicated rows are cross-system copies; app-native IST row is retained when present.
2. Standardize city names to Bengaluru, Mumbai, Gurugram and Hyderabad, trimming whitespace and mapping aliases.
3. Parse timestamps with mixed formats. Rows ending in `Z` are UTC and converted to IST (+05:30); app timestamps without timezone suffix are treated as IST per source documentation.
4. Keep refund rows separately. Their negative GMV is converted to positive `refund_gmv` and linked from `Oxxxx-R` to `Oxxxx`.
5. Exclude `is_test=True`, cancelled and refunded rows from the delivered-order analysis population. Refund values remain attached to delivered orders for net GMV/refund rate.
6. Night = 00:00–03:59 IST; launch starts 2026-09-28 00:00 IST.

## Unit economics definition
`Net revenue = 22% * (GMV - discount) + delivery fee`

`Contribution margin = net revenue - rider cost - packaging cost - night store cost`

Rider cost is hour-specific. Packaging is INR 7/order. Night store cost is INR 2,300 per night-enabled store per calendar night. There are 16 night-enabled stores and 56 nights in the launch window, i.e. 896 store-nights and INR 20,60,800 fixed night-store cost. One store-night has zero orders; its cost is included by spreading the residual across that city's night orders. City and overall contribution margin therefore include all store-night fixed costs.

## Experiment method
Customer is the randomization unit. All 42,000 assigned users are retained in denominators, including zero-order users. Primary outcome is night orders per assigned user. Welch t-tests are used for user-level frequency and margin; two-proportion z-tests for conversion; a clustered delta-method ratio CI for AOV. City balance and pre-period orders/GMV are checked. Week-by-week night orders per assigned user are used to inspect novelty.

## Key interpretation
Night orders are higher on-time than day orders but have lower AOV and higher refund rate. After all night store fixed costs, night contribution margin is negative. Free delivery increases night-order frequency, but does not significantly improve night conversion or AOV, and reduces variable contribution margin per assigned user. The treatment lift declines to approximately zero by week 8. Recommendation: do not scale blanket free delivery; test targeted offers, minimum basket thresholds and store/city-level operating guardrails.

## AI judgment
AI assisted with code scaffolding, query drafting and interpretation prompts. Outputs were checked with row-count reconciliations, duplicate-ID checks, independent SQL aggregation and statistical tests. One detected failure mode: default timestamp format inference can silently coerce one of the two timestamp formats to missing values. The pipeline explicitly uses `format='mixed'`, verifies zero missing parsed timestamps and converts UTC before night classification.

## Public links to add before submission
- GitHub repository: https://github.com/mayui9665/Zippto-Night-Owl
- Live Streamlit dashboard: https://zippto-night-owl-fnaxy6ugacknunhdajgrge.streamlit.app/
- Report PDF: Final_Analysis_Report.pdf, CFO_Memo.pdf as available in the repository.

## Publish the dashboard
1. Push this repository to GitHub and make it public.
2. Sign in to Streamlit Community Cloud and choose **New app**.
3. Select the repository and branch, set the app file path to `dashboard/app.py`, and deploy.
4. Copy the resulting public app URL into your submission form and README.

## GitHub upload commands
```bash
git init
git add .
git commit -m "Complete Zippto Night Owl analysis"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/Zippto-Night-Owl.git
git push -u origin main
```
