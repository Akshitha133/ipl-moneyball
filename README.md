# IPL Moneyball
## Auction Intelligence & Franchise Performance Analysis (2008–2026)

A MySQL-based data analytics project exploring IPL auction transactions, franchise spending, player acquisition patterns, bidding premiums and auction outcomes.

## Project Overview

This project analyzes historical IPL auction data and the December 2026 auction for the 2027 IPL season.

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

## Key Analysis Areas

1. Historical franchise spending.
2. Franchise spending comparisons.
3. Player acquisition and auction price analysis.
4. Indian vs overseas player spending.
5. Bidding premiums and price multiples.
6. Repeated unsold player patterns.
7. Player identity resolution.
8. IPL 2027 auction analysis.

## Selected Findings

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

## Project Structure

- data/ — Raw, cleaned and supporting CSV datasets.
- sql/ — Complete 20-section SQL analysis.
- documentation/ — Data sources, data dictionary and validation reports.
- dashboard/ — Dashboard development.
- README.md — Project overview.

## Data Quality

- 5,652 cleaned transaction records.
- 97.36% verification coverage.
- 36 replacement INR price rows corrected.
- Missing prices remain NULL, not zero.
- INR and USD totals are analyzed separately.
- Unresolved identity and source-quality issues are documented.

## Scope and Limitations

This project analyzes auction transactions and spending patterns. It does not evaluate actual IPL match performance or establish player value using on-field statistics.

The IPL 2027 analysis concerns auction activity in December 2026, not 2027 match performance.

## Tools Used

- MySQL
- SQL
- CSV
- Markdown

## Project Status

- [x] Data preparation and cleaning
- [x] Player identity review
- [x] Data validation
- [x] SQL analysis
- [x] Final SQL execution
- [x] Documentation
- [x] README
- [ ] Interactive dashboard
- [ ] Final portfolio presentation

---

**Focus:** SQL | Data Analytics | IPL Auction Intelligence
