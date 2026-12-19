# IPL MONEYBALL
## Auction Intelligence & Franchise Performance Analysis (2008–2026)

An end-to-end SQL and data analytics project analyzing historical Indian Premier League (IPL) auction transactions, franchise spending, player acquisition patterns, bidding premiums, and auction outcomes.

**Live Dashboard:** [Explore IPL MONEYBALL](https://ipl-moneyball-ckejwrggrgmsurrzmrwyju.streamlit.app/)

**GitHub Repository:** [Akshitha133/ipl-moneyball](https://github.com/Akshitha133/ipl-moneyball)

---

## Project Overview

IPL MONEYBALL transforms historical IPL auction transaction data into actionable analytical insights using MySQL, SQL, Python, and Streamlit.

The project covers auction activity from 2008 to 2026, including the December 2026 auction for the 2027 IPL season.

It combines structured SQL analysis with an interactive dashboard to explore franchise spending, player purchases, auction trends, and player acquisition patterns.

## Dataset Overview

| Metric | Value |
|---|---:|
| Auction transactions | 5,652 |
| Unique players | 1,800 |
| Auction years | 19 |
| Verified records | 5,503 |
| Partially verified records | 112 |
| Unverified records | 37 |
| Verification coverage | 97.36% |

## Interactive Dashboard

The project includes a deployed Streamlit dashboard connected to a cloud-hosted MySQL-compatible database.

### Dashboard Sections

1. **Auction Overview** – Key auction metrics, transaction summaries, and historical trends.
2. **Franchise Analysis** – Franchise spending comparisons and acquisition summaries.
3. **Player Analysis** – Player acquisition and auction price analysis.
4. **Auction Insights** – Deeper auction trends and spending patterns.

**Explore the dashboard:** https://ipl-moneyball-ckejwrggrgmsurrzmrwyju.streamlit.app/

## Key Analysis Areas

- Historical franchise spending.
- Franchise spending comparisons.
- Player acquisition and auction price analysis.
- Indian vs overseas player spending.
- Bidding premiums and price multiples.
- Repeated unsold player patterns.
- Player identity resolution.
- IPL 2027 auction analysis.

## Selected Analytical Findings

### IPL 2027 Auction

- 476 auction records analyzed.
- 68 players sold (14.29%).
- Fresh auction spending: ₹223.25 crore.
- 227 records classified as unsold.
- 166 records classified as retained.
- 15 records classified as traded.

Retained and traded amounts are excluded from fresh auction spending.

### Indian vs Overseas Spending

| Category | Players | Spending | Share |
|---|---:|---:|---:|
| Overseas | 21 | ₹133.55 Cr | 59.82% |
| Indian | 47 | ₹89.70 Cr | 40.18% |

### Repeated Unsold Players

- 212 players were unsold in at least three distinct auction years.
- 128 were Indian and 84 were overseas.
- 77 of the 93 players with a recorded IPL 2027 auction outcome were unsold again.

## SQL Skills Demonstrated

- Joins and aggregations
- Common Table Expressions (CTEs)
- Window functions
- RANK() and ROW_NUMBER()
- CASE statements
- Subqueries
- Conditional aggregation
- NULL handling
- Data cleaning and standardization
- Currency-aware calculations
- Data validation

## Data Quality and Validation

- 5,652 cleaned transaction records.
- 97.36% verification coverage.
- 36 replacement INR price rows corrected.
- Missing prices remain NULL rather than being treated as zero.
- INR and USD totals are analyzed separately.
- Unresolved identity and source-quality issues are documented.

## Technology Stack

| Technology | Purpose |
|---|---|
| MySQL | Relational database |
| TiDB Cloud | Cloud database hosting |
| SQL | Data analysis and querying |
| Python | Dashboard development and data processing |
| Streamlit | Interactive dashboard |
| Pandas | Data manipulation |
| Plotly | Interactive visualizations |
| Git & GitHub | Version control and project hosting |
| Streamlit Community Cloud | Dashboard deployment |

## Project Structure

```text
ipl-moneyball/
│
├── data/
│   └── Raw, cleaned and supporting CSV datasets
│
├── sql/
│   └── Complete 20-section SQL analysis
│
├── documentation/
│   └── Data sources, data dictionary and validation reports
│
├── dashboard/
│   ├── app.py
│   ├── db_connection.py
│   └── requirements.txt
│
└── README.md
```

## Scope and Limitations

This project focuses on auction transactions, spending patterns, and player acquisition trends. It does not evaluate actual IPL match performance or establish player value using on-field statistics.

The IPL 2027 analysis concerns auction activity in December 2026, not 2027 match performance.

## Project Status

- [x] Data preparation and cleaning
- [x] Player identity review
- [x] Data validation
- [x] SQL analysis and execution
- [x] Documentation
- [x] Interactive dashboard development
- [x] Cloud database integration
- [x] Streamlit deployment
- [x] Live dashboard verification
- [x] README documentation

---

**Focus Areas:** SQL | Data Analytics | Database Management | Business Intelligence | Data Visualization