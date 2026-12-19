# IPL Moneyball (2008–2026) — Data Validation Report

## 1. Executive Summary

- **Raw Input File (`ipl_auction_raw.csv`)**: `341` rows (exact untouched preservation of `IPL_Auction_Tracker_Collected_Entries_2008_2026.csv`).
- **Cleaned Master Dataset (`ipl_auction_cleaned.csv`)**: `5,176` verified transaction records across **19 IPL seasons (2008–2026)** and **19 calendar years (2008–2026)** covering `1,689` unique players and `15` canonical franchises.
- **Missing & Audit Log (`ipl_auction_missing_records.csv`)**: `613` rows documenting `578` retained dataset records with one or more undisclosed/unarchived attributes (excluding structurally NULL fields such as `team` and `final_price` on `UNSOLD` records or `base_price` on `RETAINED`/`TRADED`/`DRAFTED` records) plus `35` raw-input audit corrections/exclusions.
- **Completeness Statement**: **Do not treat all 19 years as uniformly complete for every transaction category.** While `SOLD`, `RTM` (except 1 unverified 2014 KXIP RTM slot), `DRAFTED`, `TRADED`, and `REPLACEMENT` records are verified across 2008–2026, and `2021–2026` have complete official `UNSOLD` and `RETAINED` rosters from `iplt20.com`, **full `UNSOLD` player pools for 2009–2020** and **full non-mega-auction `RETAINED` rosters for 2009–2010, 2012–2013, and 2015–2017** are incomplete/unarchived in public official APIs.

---

## 2. Raw Input Audit (`ipl_auction_raw.csv`)

Inspecting `IPL_Auction_Tracker_Collected_Entries_2008_2026.csv` (`341` rows) revealed the following structural gaps and data defects:

1. **Truncated Sample & Missing Year**:
   - Seasons `2008–2023` were each capped at exactly `20` rows.
   - Season `2024` was completely missing (`0` rows).
   - Season `2025` had only `8` rows and `2026` had only `13` rows.
2. **2018 INR Price Scale Defect (10x Too Small) — 14 Raw Rows**:
   - All `14` priced rows in `2018` (`SOLD`, `REPLACEMENT`, `UNSOLD`) were scaled down by a factor of `10` (e.g., `200,000` INR instead of `2,000,000` INR for ₹20 lakh; `2,000,000` INR instead of `20,000,000` INR for ₹2 crore).
   - All `14` defects were corrected to actual INR rupees using official 2018 auction/base-price records and logged under `CORRECTED_RAW_10X_PRICE_SCALE`.
3. **Withdrawn/Injured Players Misclassified as `REPLACEMENT` — 17 Raw Rows**:
   - In `2019` (`7` rows: `Adam Milne`, `Anrich Nortje`, `Harshal Patel`, `Kamlesh Nagarkoti`, `Lungi Ngidi`, `Nathan Coulter-Nile`, `Shivam Mavi`) and `2022` (`10` rows: `Adam Milne`, `Alex Hales`, `Arshad Khan`, `Luvnith Sisodia`, `Mark Wood`, `Nathan Coulter-Nile`, `Rasikh Salam`, `Saurabh Dubey`, `Suryakumar Yadav`, `Tymal Mills`), the raw file tagged withdrawn/injured players as `REPLACEMENT`.
   - These `17` erroneous rows were excluded from `REPLACEMENT` status (the actual incoming replacement players were extracted from Wikipedia withdrawal/replacement tables) and logged under `EXCLUDED_RAW_WITHDRAWN_AS_REPLACEMENT`.
4. **Misclassified Player Statuses — 2 Raw Rows**:
   - `Thisara Perera` (`2010`, CSK, `$50,000`): listed as `DRAFTED` in raw CSV; reclassified to `SOLD` (2010 IPL auction purchase).
   - `Murali Kartik` (`2013`, RCB, `$400,000`): listed as `SOLD` in raw CSV; reclassified to `TRADED` (transferred from Pune Warriors India ahead of IPL 2013).
5. **Incorrect Player Roles — 2 Raw Rows**:
   - `Matthew Hayden` (`2010`, CSK): listed as `Allrounder` -> corrected to `Batter`.
   - `Charl Langeveldt` (`2012`, RCB): listed as `Batter` -> corrected to `Bowler`.
6. **Season vs. Calendar Year Conflation**:
   - Raw `tracker_year` recorded IPL season (`2025` for Nov 2024 mega auction, `2026` for Dec 2025 mini auction) rather than auction calendar year. Both `auction_year` and `ipl_season` are now explicitly separated.
7. **High Missingness in Raw Input**:
   - `role`: `241` missing (`70.7%`)
   - `base_price`: `255` missing (`74.8%`)
   - `final_price`: `221` missing (`64.8%`)
   - `team`: `61` missing (`17.9%`, including `47` non-`UNSOLD` replacement rows)

---

## 3. Validation Checks on Cleaned Dataset (`ipl_auction_cleaned.csv`)

| Validation Check | Result | Details |
|---|---|---|
| **Duplicate Transactions** | **PASS (0 exact duplicates)** | Deduplicated on `(ipl_season, player_name, player_status, team_normalized)` prioritizing official `iplt20.com` > Wikipedia > Raw Tracker CSV (`3` exact duplicates removed). Players appearing with *different* statuses in the same season (e.g., `UNSOLD` then `REPLACEMENT`, `RETAINED` then `TRADED`, or `Mayank Markande` traded twice before IPL 2020) are preserved as distinct transactions. |
| **Missing Player Names** | **PASS (0 missing)** | `0` NULL/blank `player_name` values. Broken MediaWiki template strings (`[[ national cricket team|]]`, `{{country data ...}}`) in 2020 empty replacement cells were filtered out. |
| **Missing Team Names** | **PASS (0 unexpected)** | `0` missing `team_raw` / `team_normalized` values across all `3,253` non-`UNSOLD` records. All `1,923` `UNSOLD` records correctly have `NULL` team fields. |
| **Invalid Prices** | **PASS (0 invalid)** | `0` negative or zero prices. `3` `0.0` placeholder values in official `iplt20.com` JSON (`Saurabh Kumar` 2021 `base_price`, `Finn Allen` 2023 `final_price`, `Shivam Singh` 2023 `base_price`) were converted to `NULL`. `0` `SOLD`/`RTM` rows have `final_price < base_price`. |
| **Incorrect Currencies** | **PASS (0 mismatches)** | Strictly `USD` for seasons `2008–2013` (`628` rows) and `INR` for seasons `2014–2026` (`4,548` rows). No cross-currency mixing or unverified FX conversions applied. |
| **Unexpected Auction Years** | **PASS (Verified 2008–2026)** | `auction_year` spans `2008–2026` and distinguishes calendar year from `ipl_season` (e.g., Dec 2018 auction -> `auction_year=2018, ipl_season=2019`; Dec 2025 auction -> `auction_year=2025, ipl_season=2026`; Mar–May 2026 replacements -> `auction_year=2026, ipl_season=2026`). Note: the Dec 2026 IPL 2027 mini-auction (`iplt20.com/auction/2027`) is excluded as outside the 2008–2026 IPL season scope. |
| **Inconsistent Player Names** | **PASS (Canonicalized)** | Unified dot/spacing/spelling variants (`Auqib Dar`/`Auqib Nabi Dar` -> `Auqib Nabi`, `C Hari Nishaanth` -> `Hari Nishanth`, `Mujeeb Zadran` -> `Mujeeb Ur Rahman`, `Mahendra Singh Dhoni` -> `MS Dhoni`, `K.C. Cariappa` -> `KC Cariappa`, `Mohammad Shami`/`Siraj` -> `Mohammed Shami`/`Siraj`, `Akshar Patel` -> `Axar Patel`, etc.). Distinct players sharing a name (`Amit Mishra` SRH leg-spinner vs `Amit Mishra` RR uncapped pacer in 2014; senior `Mohammad Kaif` vs 2024/2025 `Mohammed Kaif`) were kept distinct. |
| **Inconsistent Franchise Names** | **PASS (Mapped cleanly)** | Historical names (`Delhi Daredevils`, `Kings XI Punjab`, `Royal Challengers Bangalore`) preserved in `team_raw`/`team_code_raw` and mapped in `team_normalized` (`DC`, `PBKS`, `RCB`). Defunct franchises (`Deccan Chargers` `DCH`, `Kochi Tuskers Kerala` `KTK`, `Pune Warriors India` `PWI`, `Rising Pune Supergiant` `RPS`, `Gujarat Lions` `GL`) remain strictly separate. Fixed Wikipedia typos (`Delhi Dardevils`, `Sunrisers  Hyderabad`). |

---

## 4. Missing Values Breakdown (`ipl_auction_cleaned.csv`, `n = 5,176`)

| Column | Non-Null | Null / Blank | Null % | Notes |
|---|---|---|---|---|
| `auction_year` | 5,176 | 0 | 0.0% | Complete |
| `ipl_season` | 5,176 | 0 | 0.0% | Complete |
| `player_name` | 5,176 | 0 | 0.0% | Complete |
| `player_role` | 4,876 | 300 | 5.8% | Missing mainly in 2008–2013 signings/retentions and unprofiled replacements |
| `player_status` | 5,176 | 0 | 0.0% | Complete |
| `base_price` | 3,646 | 1,530 | 29.6% | Structurally NULL for `RETAINED` (1,098), `DRAFTED` (198), `TRADED` (82), `REPLACEMENT` (123); missing for `16` `SOLD` (14 in 2008 Auction-2, 1 in 2021, 1 in 2023) and `13` `UNSOLD` (2008 Auction-2) |
| `final_price` | 2,880 | 2,296 | 44.4% | Structurally NULL for `UNSOLD` (1,923); undisclosed in source records for `159` `DRAFTED`, `90` `RETAINED`, `88` `REPLACEMENT`, `36` `TRADED`; `0` missing for `SOLD` & `RTM` |
| `currency` | 5,176 | 0 | 0.0% | Complete (`USD` 2008–2013, `INR` 2014–2026) |
| `team_raw` | 3,253 | 1,923 | 37.2% | Structurally NULL for `UNSOLD` (1,923); `0` missing for non-`UNSOLD` |
| `team_code_raw` | 3,253 | 1,923 | 37.2% | Structurally NULL for `UNSOLD` (1,923) |
| `team_normalized` | 3,253 | 1,923 | 37.2% | Structurally NULL for `UNSOLD` (1,923) |
| `nationality` | 4,209 | 967 | 18.7% | Omitted in 2009–2013/2016–2017 Wikipedia summary tables & raw tracker entries |
| `source_url` | 5,176 | 0 | 0.0% | Complete |
| `notes` | 665 | 4,511 | 87.2% | Populated only where context/notes apply |

---

## 5. Incomplete or Unverified Coverage by Year

1. **2008–2020 `UNSOLD` Player Pools**:
   - Official `iplt20.com` auction archives currently expose machine-readable JSON only from **2021–2027** (`2008–2020` return HTTP 404).
   - Consequently, `2008` contains `15` unsold records from Wikipedia Auction-1/2/U19 tables, `2018–2020` contain `8` partial unsold entries preserved from the raw tracker CSV (`4` in 2018, `1` in 2019, `3` in 2020), and `2009–2017` have `0` unsold records.
2. **Non-Mega-Auction `RETAINED` Squads (2009, 2010, 2012, 2013, 2015, 2016, 2017)**:
   - Complete pre-season retention lists for all franchises were consistently archived starting in `2019` (`2019–2026`) plus mega-auction retention lists (`2011, 2014, 2018, 2022, 2025`).
   - For `2009, 2010, 2012, 2013, 2015, 2016, 2017`, `RETAINED` entries (`9–20` per season) reflect verified partial squad records preserved from `IPL_Auction_Tracker_Collected_Entries_2008_2026.csv` and Wikipedia re-signings (`2009`).
3. **2014 RTM Identification (12 of 13 Verified)**:
   - IPL 2014 summary tables record `13` total RTM cards used across franchises. `12` are confirmed and tagged `RTM` (`6` marked `[RTM]` in Wikipedia + `6` verified from historical records: `Faf du Plessis`, `Yusuf Pathan`, `Jacques Kallis`, `Kevin Pietersen`, `Amit Mishra` [SRH], `Darren Sammy`). The `1` remaining Kings XI Punjab RTM card (between `Shaun Marsh` and `Mandeep Singh`) was not unambiguously confirmed in primary records and remains `SOLD` rather than guessed.
4. **2026 Calendar Year Note**:
   - Within the 2008–2026 IPL season scope, `auction_year = 2026` contains `24` in-season `REPLACEMENT` signings (March–May 2026 for `ipl_season = 2026`), while the IPL 2026 mini-auction itself took place on Dec 16, 2025 (`auction_year = 2025, ipl_season = 2026`).
