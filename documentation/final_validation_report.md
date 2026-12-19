# IPL Moneyball (2008–2026 Auction Calendar Years) — Final Validation Report

**Report Date:** 2026-12-18  
**Primary Dataset:** `ipl_auction_cleaned_v2.csv` (`5,652` rows, `18` columns)  
**Supporting Deliverables:** `ipl_auction_player_aliases.csv` (`58` rows), `ipl_auction_corrections_log.csv` (`196` rows), `ipl_auction_unverified_records.csv` (`149` rows).  
**Preserved Prior Files (Unmodified):** `IPL_Auction_Tracker_Collected_Entries_2008_2026.csv`, `ipl_auction_raw.csv`, `ipl_auction_cleaned.csv`, `ipl_auction_missing_records.csv`, `ipl_auction_validation_report.md`, `ipl_auction_data_dictionary.md`, `data_sources.md`, `second_validation_report.md`.

> **Verification Disclaimer:** This dataset is **not 100% externally verified**. Of `5,652` total transactions, `5,503` (`97.36%`) are `VERIFIED`, `112` (`1.98%`) are `PARTIALLY_VERIFIED`, and `37` (`0.65%`) remain `UNVERIFIED` (detailed in `ipl_auction_unverified_records.csv`). In addition, `1` 2014 Kings XI Punjab RTM slot (`Shaun Marsh` vs. `Mandeep Singh`) remains unresolved and is not guessed.

---

## 1. Full Count & Status Reconciliation (`ipl_auction_cleaned_v2.csv`)

### A. Overall Breakdown by Scope (`auction_event`)
| `auction_event` | `auction_year` | `ipl_season` | Rows | Description |
|---|---|---|---|---|
| `IPL_2008_2026_CYCLE` | `2008–2025` | `2008–2026` | `5,152` | All IPL 2008–2026 auctions, retentions, trades, drafts, and 2008–2025 replacements |
| `IPL_2026_INSEASON_REPLACEMENT` | `2026` | `2026` | `24` | March–May 2026 mid-season replacements for IPL 2026 |
| `IPL_2027_AUCTION_DEC_2026` | `2026` | `2027` | `476` | December 16, 2026 IPL 2027 Mini-Auction (Goa) + pre-auction retentions & trades |
| **Total (`ipl_auction_cleaned_v2.csv`)** | **`2008–2026`** | **`2008–2027`** | **`5,652`** | **`5,176` (`v1`) + `476` (`Dec 2026 IPL 2027`) = `5,652`** |

### B. Status Counts (`v1` vs. `IPL 2027 Dec 2026` vs. `v2 Total`)
| `player_status` | `v1` (`2008–2026` Seasons) | `IPL 2027` (`Dec 2026`) | `v2` Total |
|---|---|---|---|
| `UNSOLD` | 1,923 | 227 | **2,150** |
| `SOLD` | 1,611 | 68 | **1,679** |
| `RETAINED` | 1,106 | 166 | **1,272** |
| `REPLACEMENT` | 217 | 0 | **217** |
| `DRAFTED` | 198 | 0 | **198** |
| `TRADED` | 82 | 15 | **97** |
| `RTM` | 39 | 0 | **39** |
| **Total** | **5,176** | **476** | **5,652** |

### C. Separate Summary of the `476` December 16, 2026 IPL 2027 Records
- **Event:** TATA IPL 2027 Player Auction (Mini-Auction), held **December 16, 2026** at ITC Grand Goa (`auction_year = 2026`, `ipl_season = 2027`, `auction_event = 'IPL_2027_AUCTION_DEC_2026'`, `currency = 'INR'`).
- **Source:** Official `iplt20.com` endpoints (`https://www.iplt20.com/auction/2027`, `/sold`, `/unsold`, `/teams`).
- **Counts:** `68` `SOLD` (₹223.25 crore total spent; top buy `Matheesha Pathirana` to `MI` for ₹28 crore), `0` `RTM`, `227` `UNSOLD`, `166` `RETAINED`, `15` `TRADED` (`68 + 166 + 15 = 249` total squad players across 10 franchises, matching `teams.json` `totalPlayers`).
- **Performance Data Scope:** No IPL 2027 match/performance statistics are included (`ipl_season = 2027` has not been played as of 2026-12-18). The `24` `2026` in-season replacements remain isolated under `auction_event = 'IPL_2026_INSEASON_REPLACEMENT'`.

---

## 2. Confirmation of All `36` Replacement INR Price Corrections

Re-parsing directly from the original Wikipedia HTML price strings (replacing the buggy `"lac" in header` substring check with whole-word `\b(?:lac|lacs|lakh|lakhs)\b`) corrected **all `36` under-scaled replacement rows** (`45` field-level updates: `14` `base_price` + `31` `final_price`), leaving **`0` INR rows `< 1,000,000`** in `ipl_auction_cleaned_v2.csv`:

| Season | `player_id` | Player | Field | Old (`v1`) | Corrected (`v2`) | Original Source String |
|---|---|---|---|---:|---:|---|
| 2019 | `IPL_P0374` | Dale Steyn | `base_price` | 150,000 | 15,000,000 | `₹ 1.50 crore (US$160,245.00)` |
| 2020 | `IPL_P0045` | Adam Zampa | `base_price` | 150,000 | 15,000,000 | `₹ 1.5 crore (US$160,245.00)` |
| 2020 | `IPL_P0637` | James Pattinson | `base_price` | 100,000 | 10,000,000 | `₹ 1 crore (US$106,830.00)` |
| 2021 | `IPL_P0047` | Adil Rashid | `base_price` | 150,000 | 15,000,000 | `₹ 1.5 crore (US$160,245.00)` |
| 2021 | `IPL_P0487` | Evin Lewis | `base_price` | 100,000 | 10,000,000 | `₹ 1 crore (US$106,830.00)` |
| 2021 | `IPL_P0645` | Jason Behrendorff | `base_price`, `final_price` | 100,000 / 100,000 | 10,000,000 / 10,000,000 | `₹ 1 crore (US$106,830.00)` |
| 2021 | `IPL_P0647` | Jason Roy | `base_price`, `final_price` | 200,000 / 200,000 | 20,000,000 / 20,000,000 | `₹ 2 crore (US$213,660.00)` |
| 2022 | `IPL_P0005` | Aaron Finch | `base_price`, `final_price` | 150,000 / 150,000 | 15,000,000 / 15,000,000 | `₹ 1.5 crore (US$160,000)` |
| 2022 | `IPL_P0135` | Andrew Tye | `base_price`, `final_price` | 150,000 / 150,000 | 15,000,000 / 15,000,000 | `₹ 1.5 crore (US$160,000)` |
| 2023 | `IPL_P0351` | Chris Jordan | `base_price`, `final_price` | 200,000 / 200,000 | 20,000,000 / 20,000,000 | `₹ 2 crore (US$210,000)` |
| 2023 | `IPL_P0647` | Jason Roy | `base_price`, `final_price` | 150,000 / 280,000 | 15,000,000 / 28,000,000 | `₹ 1.5 crore` / `₹ 2.8 crore` |
| 2023 | `IPL_P0751` | Kedar Jadhav | `final_price` | 100,000 | 10,000,000 | `₹ 1 crore (US$110,000)` |
| 2023 | `IPL_P0941` | Michael Bracewell | `base_price`, `final_price` | 100,000 / 100,000 | 10,000,000 / 10,000,000 | `₹ 1 crore (US$110,000)` |
| 2023 | `IPL_P1292` | Riley Meredith | `base_price`, `final_price` | 150,000 / 150,000 | 15,000,000 / 15,000,000 | `₹ 1.50 crore (US$160,000)` |
| 2024 | `IPL_P0912` | Matt Henry | `final_price` | 125,000 | 12,500,000 | `₹ 1.25 crore (US$130,000)` |
| 2024 | `IPL_P1145` | Phil Salt | `base_price`, `final_price` | 150,000 / 150,000 | 15,000,000 / 15,000,000 | `₹ 1.5 crore (US$160,000)` |
| 2024 | `IPL_P1449` | Shamar Joseph | `final_price` | 300,000 | 30,000,000 | `₹ 3 crore (US$320,000)` |
| 2025 | `IPL_P0421` | Dewald Brevis | `final_price` | 220,000 | 22,000,000 | `₹ 2.2 crore (US$240,000)` |
| 2025 | `IPL_P0692` | Jonny Bairstow | `final_price` | 525,000 | 52,500,000 | `₹ 5.25 crore (US$560,000)` |
| 2025 | `IPL_P0806` | Kyle Jamieson | `final_price` | 200,000 | 20,000,000 | `₹ 2 crore (US$210,000)` |
| 2025 | `IPL_P0926` | Mayank Agarwal | `final_price` | 100,000 | 10,000,000 | `₹ 1 crore (US$110,000)` |
| 2025 | `IPL_P0962` | Mitchell Owen | `final_price` | 300,000 | 30,000,000 | `₹ 3 crore (US$320,000)` |
| 2025 | `IPL_P1012` | Mujeeb Ur Rahman | `final_price` | 200,000 | 20,000,000 | `₹ 2 crore (US$210,000)` |
| 2025 | `IPL_P1030` | Mustafizur Rahman | `final_price` | 600,000 | 60,000,000 | `₹ 6 crore (US$640,000)` |
| 2025 | `IPL_P1041` | Nandre Burger | `final_price` | 350,000 | 35,000,000 | `₹ 3.5 crore (US$370,000)` |
| 2025 | `IPL_P1286` | Richard Gleeson | `final_price` | 100,000 | 10,000,000 | `₹ 1 crore (US$110,000)` |
| 2025 | `IPL_P1435` | Sediqullah Atal | `final_price` | 125,000 | 12,500,000 | `₹ 1.25 crore (US$130,000)` |
| 2025 | `IPL_P1461` | Shardul Thakur | `final_price` | 200,000 | 20,000,000 | `₹ 2 crore (US$210,000)` |
| 2025 | `IPL_P1638` | Tim Seifert | `final_price` | 200,000 | 20,000,000 | `₹ 2 crore (US$210,000)` |
| 2025 | `IPL_P1753` | William O'Rourke | `final_price` | 300,000 | 30,000,000 | `₹ 3 crore (US$320,000)` |
| 2026 | `IPL_P0395` | Dasun Shanaka | `final_price` | 200,000 | 20,000,000 | `₹ 2 crore (US$210,000)` |
| 2026 | `IPL_P0398` | David Payne | `final_price` | 150,000 | 15,000,000 | `₹ 1.5 crore (US$160,000)` |
| 2026 | `IPL_P0512` | George Linde | `final_price` | 100,000 | 10,000,000 | `₹ 1 crore (US$110,000)` |
| 2026 | `IPL_P0514` | Gerald Coetzee | `final_price` | 200,000 | 20,000,000 | `₹ 2 crore (US$210,000)` |
| 2026 | `IPL_P1286` | Richard Gleeson | `final_price` | 160,000 | 16,000,000 | `₹ 1.6 crore (US$170,000)` |
| 2026 | `IPL_P1547` | Spencer Johnson | `final_price` | 150,000 | 15,000,000 | `₹ 1.5 crore (US$160,000)` |

---

## 3. Player Identity, Aliases & Homonym Disambiguation

- **Unique `player_id`s:** `1,800` surrogate IDs (`IPL_P0001`–`IPL_P1800`) across `1,795` unique `player_name` strings (`ipl_auction_player_aliases.csv`: `58` rows).
- **Name Unifications Completed:** `Francois du Plessis` → `Faf du Plessis` (`IPL_P0496`), `Lokesh Rahul` → `KL Rahul` (`IPL_P0796`), `Will O'Rourke` → `William O'Rourke` (`IPL_P1753`), `Rajangad Bawa` → `Raj Angad Bawa` (`IPL_P1241`), plus all previously mapped initials/spelling variants.
- **Homonymous Players Disambiguated (5-entity split across `11` `player_id`s):**
  1. **`Amit Mishra`**:
     - `IPL_P0119` (`INDIA_LEG_SPINNER`): `2008` DD, `2011` DCH, `2014` SRH (`RTM`), `2015–2021` DD/DC, `2022` `UNSOLD`, `2023–2024` LSG.
     - `IPL_P0120` (`UP_FAST_BOWLER`): `2014` RR (`SOLD` ₹10L), `2016` GL (`SOLD` ₹10L).
  2. **`Rohit Sharma`**:
     - `IPL_P1322` (`INDIA_MI_CAPTAIN`): `2008–2010` DCH, `2011–2027` MI.
     - `IPL_P1323` (`UNCAPPED_2021_AUCTION`): `2021` `UNSOLD` (₹20L; note that `iplt20.com` 2021 JSON erroneously reused MI captain Rohit Sharma's CMS `id=137` on the unsold entry).
  3. **`Lalit Yadav`**:
     - `IPL_P0816` (`DELHI_ALLROUNDER`): `2020–2024` DC (`SOLD`/`RETAINED`), `2025–2027` `UNSOLD` (after DC release).
     - `IPL_P0817` (`VIDARBHA_2024_AUCTION`): `2024` `UNSOLD` (₹30L; `iplt20.com` 2024 JSON reused `id=58265` while DC's Lalit Yadav was retained).
  4. **`Shashank Singh`**:
     - `IPL_P1463` (`CHHATTISGARH_PBKS`): `2017` DD, `2019–2020` RR, `2021` `UNSOLD`, `2022` SRH, `2023` `UNSOLD`, `2024` PBKS (`SOLD`), `2025–2027` PBKS (`RETAINED`). Note: `iplt20.com` swapped CMS IDs (`59919` vs `190`) in 2024–2026 before restoring `id=190` in 2027.
     - `IPL_P1462` (`BENGAL_2024_AUCTION`): `2024` `UNSOLD` (₹20L).
  5. **`Mohammad Kaif` / `Mohammed Kaif`**:
     - `IPL_P0974` (`INDIA_SENIOR_BATTER`): `2008` RR, `2010` KXIP, `2011` RCB.
     - `IPL_P0973` (`ALLROUNDER_2024_AUCTION`): `2024` `UNSOLD` (`All-Rounder`, ₹20L, `id=59944`).
     - `IPL_P0982` (`BENGAL_BOWLER`): `2024` `UNSOLD` (`Bowler`, ₹20L, `id=59972`).

---

## 4. Source Quality Audit & Unverified Records (`149` Rows)

Investigating the `154` rows that previously cited only `IPL_Auction_Tracker_Collected_Entries_2008_2026.csv` and the `2014` RTMs yielded:
- **`11` rows upgraded to `VERIFIED`:**
  - `8` `UNSOLD` rows (`2018`: `Baba Indrajith`, `Jack Wildermuth`, `Pratyush Singh`, `Umar Nazir Mir`; `2019`: `Qais Ahmad`; `2020`: `Kesrick Williams`, `Mark Wood`, `Vinay Kumar`) verified via Indian Express, ABP Live, and Hindustan Times auction records.
  - `2` `2010` CSK rows (`Thisara Perera` `SOLD`, `Doug Bollinger` `REPLACEMENT`) verified via `https://en.wikipedia.org/wiki/2010_Chennai_Super_Kings_season`.
  - `1` `2013` RCB trade (`Murali Kartik`) verified via NDTV/transfer reports.
- **`106` rows upgraded to `PARTIALLY_VERIFIED` (`WIKIPEDIA_FRANCHISE_SEASON`):**
  - `2010` (`15`), `2011` (`7`), `2012` (`17`), `2013` (`7`), `2015` (`20`), `2016` (`20`), `2017` (`20`): Squad membership (player + team + season) is confirmed on the corresponding Wikipedia franchise-season pages, while exact FX-converted USD salaries (`2010–2013`) or `RETAINED`/`DRAFTED` distinctions lack independent primary confirmation.
- **`37` rows retained as `UNVERIFIED` (`LOCAL_RAW_TRACKER_CSV`):**
  - `2009` (`19`: CSK 3, KKR 1, RCB 7, RR 8), `2011` (`13`: RR 10, RCB 3), `2012` (`3`: RCB), `2013` (`2`: RCB) — Wikipedia season pages for those teams/years lack full squad rosters, so these records rely solely on the user-provided raw CSV.
- **`6` `2014` `RTM` rows flagged as `PARTIALLY_VERIFIED` (`WIKIPEDIA_AND_SECONDARY_ARCHIVE`):**
  - Wikipedia's 2014 table explicitly tags `6` RTMs (`Harshal Patel`, `Kedar Jadhav`, `Parvinder Awana`, `Pragyan Ojha`, `Pravin Tambe`, `Shahbaz Nadeem` → `VERIFIED`); the other `6` (`Amit Mishra` SRH, `Darren Sammy`, `Faf du Plessis`, `Jacques Kallis`, `Kevin Pietersen`, `Yusuf Pathan`) are confirmed in secondary historical archives (`PARTIALLY_VERIFIED`).
  - **Unresolved `1` KXIP RTM (`2014`):** Summary tables record `2` KXIP RTMs (`Parvinder Awana` + `1` unresolved between `Shaun Marsh` and `Mandeep Singh`). Neither is guessed as `RTM`; both remain `SOLD`.

---

## 5. Final Integrity & Duplicate Checks (`ipl_auction_cleaned_v2.csv`)

| Check | Result |
|---|---|
| Duplicate `(player_id, auction_year, ipl_season, player_status, team_normalized)` | **`0` duplicates** |
| Duplicate `(player_id, ipl_season, player_status)` | **`1` pair** (`2020` `Mayank Markande` traded twice: `MI→DC` then `DC→RR`) |
| `INR` rows with `base_price` or `final_price` `< 1,000,000` | **`0` rows** |
| `SOLD` / `RTM` missing or non-positive `final_price` | **`0` rows** (`1,718` / `1,718` valid) |
| `UNSOLD` with assigned team or `final_price` | **`0` rows** (`2,150` / `2,150` NULL) |
| Non-`UNSOLD` missing `team_raw` / `team_normalized` | **`0` rows** (`3,502` / `3,502` populated) |
| Missing `player_role` / `base_price` / `final_price` / `nationality` | `299` / `1,711` / `2,523` / `967` (`NULL`, never `0`) |

---

## 6. Final MySQL Analysis Execution — December 18, 2026

The complete SQL analysis script (`sql/ipl_moneyball_analysis.sql`) was executed against the `ipl_moneyball` database after the currency-display corrections and final query updates.

**Execution result:** Successful. The script completed and returned to the MySQL prompt without SQL errors.

### Database validation summary

| Metric | Final result |
|---|---:|
| Total auction transactions | 5,652 |
| Unique players | 1,800 |
| Distinct auction years | 19 |
| Verified records | 5,503 |
| Partially verified records | 112 |
| Unverified records | 37 |
| Missing final prices | 2,523 |
| Missing base prices | 1,711 |
| Missing verification statuses | 0 |
| Classified verification records | 5,652 |
| Verification coverage | 97.36% |

### Verification calculations

- VERIFIED: 5,503 / 5,652 = 97.36%.
- PARTIALLY_VERIFIED: 112 / 5,652 = 1.98%.
- UNVERIFIED: 37 / 5,652 = 0.65%.
- All 5,652 records belong to one of the three recognized verification categories.

### SQL analysis corrections

The final SQL review standardized INR price presentation into Indian Rupees Crores:

- INR values are divided by 10,000,000 for Crore-based display.
- USD values remain in USD and are not mixed with INR totals.
- Currency-independent ratios, multiples and percentages remain unchanged.
- Missing prices remain NULL and are not treated as zero.
- The December 2026 IPL 2027 auction analysis uses SOLD transactions for fresh auction spending calculations; retained and traded amounts are not counted as fresh auction purchases.

### Scope and limitations

This project analyzes auction transactions, franchise spending, player categories, bidding premiums and repeated-unsold patterns. It does not evaluate actual IPL match performance or establish player value using on-field statistics.

The IPL 2027 season had not been played as of December 18, 2026. Therefore, the 2027 analysis concerns auction activity, not 2027 match performance.

**Final status:** The 20-section MySQL analysis script executed successfully. The database validation summary matches the documented dataset totals. Dashboard development and final portfolio presentation remain separate project tasks.

