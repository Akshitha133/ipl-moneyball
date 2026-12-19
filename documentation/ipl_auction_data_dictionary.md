# IPL Moneyball (2008–2026) — Data Dictionary

This document defines the schema, analytical rules, franchise mappings, and SQL/Pandas/Power BI conventions for `ipl_auction_cleaned.csv`, `ipl_auction_raw.csv`, and `ipl_auction_missing_records.csv`.

---

## 1. Schema: `ipl_auction_cleaned.csv` (`5,176` rows, `14` columns)

| Column Name | Pandas Dtype | Suggested MySQL Type | Power BI Type | Nullable | Description |
|---|---|---|---|---|---|
| `auction_year` | `int64` | `SMALLINT NOT NULL` | Whole Number | No | Calendar year in which the auction or transaction occurred (`2008–2026`). Distinguished from `ipl_season`. |
| `ipl_season` | `int64` | `SMALLINT NOT NULL` | Whole Number | No | Target IPL tournament season (`2008–2026`). |
| `player_name` | `object` (`str`) | `VARCHAR(100) NOT NULL` | Text | No | Standardized player full name (`1,689` unique players). |
| `player_role` | `object` (`str`) | `VARCHAR(20) NULL` | Text | Yes | Standardized playing role: `Batter`, `Bowler`, `All-Rounder`, `WK-Batter`, or `NULL` when unverified. |
| `player_status` | `object` (`str`) | `VARCHAR(20) NOT NULL` | Text | No | Acquisition/transaction category: `SOLD`, `UNSOLD`, `RETAINED`, `RTM`, `REPLACEMENT`, `TRADED`, `DRAFTED`. |
| `base_price` | `float64` | `DECIMAL(14,2) NULL` | Decimal Number | Yes | Auction reserve/base price in original currency units (`USD` dollars or `INR` rupees). `NULL` when N/A or unarchived (never `0`). |
| `final_price` | `float64` | `DECIMAL(14,2) NULL` | Decimal Number | Yes | Final winning bid, retention salary, trade value, or replacement fee in original currency units. `NULL` for `UNSOLD` or undisclosed values (never `0`). |
| `currency` | `object` (`str`) | `CHAR(3) NOT NULL` | Text | No | Transaction currency: `USD` (`2008–2013`) or `INR` (`2014–2026`). Original currency preserved without mixing. |
| `team_raw` | `object` (`str`) | `VARCHAR(50) NULL` | Text | Yes | Historical franchise name active during that season (e.g., `Delhi Daredevils`, `Kings XI Punjab`). `NULL` for `UNSOLD`. |
| `team_code_raw` | `object` (`str`) | `VARCHAR(10) NULL` | Text | Yes | Historical franchise abbreviation (`DD`, `KXIP`, `DCH`, etc.). `NULL` for `UNSOLD`. |
| `team_normalized` | `object` (`str`) | `VARCHAR(10) NULL` | Text | Yes | Canonical franchise code mapping rebranded franchises (`DD`→`DC`, `KXIP`→`PBKS`) while isolating defunct franchises (`DCH`, `KTK`, `PWI`, `RPS`, `GL`). `NULL` for `UNSOLD`. |
| `nationality` | `object` (`str`) | `VARCHAR(50) NULL` | Text | Yes | Player country/nationality where available in official/Wikipedia records. |
| `source_url` | `object` (`str`) | `VARCHAR(255) NOT NULL` | Text (Web URL) | No | Primary verifiable source URL or raw tracker reference for the record. |
| `notes` | `object` (`str`) | `VARCHAR(255) NULL` | Text | Yes | Contextual metadata (e.g., replaced player name, trade origin team, RTM flag, draft label, or raw correction note). |

---

## 2. Analytical Rules for `player_status`

To prevent double-counting or inflating auction spend in SQL/Power BI measures:

| `player_status` | Count | Newly Auctioned Spend? | Analytical Definition |
|---|---|---|---|
| `SOLD` | 1,611 | **Yes** | Player acquired via open bidding at the IPL player auction. |
| `RTM` | 39 | **Yes (Auction RTM)** | Player reclaimed during the auction via Right-to-Match card (2014, 2018, 2025). Counted as auction acquisition/spend, flagged separately from open `SOLD`. |
| `UNSOLD` | 1,923 | **No** | Player went unsold in the auction (`team_*` and `final_price` are `NULL`). |
| `RETAINED` | 1,106 | **No** | Existing squad player retained prior to the auction. **Must be excluded** from newly purchased auction player counts and auction hammer spend. |
| `DRAFTED` | 198 | **No** | Pre-auction/uncapped/expansion draft signing outside open bidding (2008 Icon & U-19/direct signings, 2016 RPS/GL draft, 2022 GT/LSG draft). |
| `TRADED` | 82 | **No** | Franchise-to-franchise player trade/transfer outside open bidding. |
| `REPLACEMENT` | 217 | **No** | Mid-season/pre-season injury or withdrawal replacement signing. **Must be excluded** from original auction purchase counts. |

---

## 3. Franchise Mapping Table (`team_raw` → `team_normalized`)

| `team_raw` | `team_code_raw` | `team_normalized` | Active Status | Seasons Active |
|---|---|---|---|---|
| `Chennai Super Kings` | `CSK` | `CSK` | Active (Suspended 2016–2017) | 2008–2015, 2018–2026 |
| `Mumbai Indians` | `MI` | `MI` | Active | 2008–2026 |
| `Kolkata Knight Riders` | `KKR` | `KKR` | Active | 2008–2026 |
| `Rajasthan Royals` | `RR` | `RR` | Active (Suspended 2016–2017) | 2008–2015, 2018–2026 |
| `Royal Challengers Bangalore` | `RCB` | `RCB` | Active (Renamed 2024) | 2008–2023 |
| `Royal Challengers Bengaluru` | `RCB` | `RCB` | Active | 2024–2026 |
| `Delhi Daredevils` | `DD` | `DC` | Active (Renamed 2019) | 2008–2018 |
| `Delhi Capitals` | `DC` | `DC` | Active | 2019–2026 |
| `Kings XI Punjab` | `KXIP` | `PBKS` | Active (Renamed 2021) | 2008–2020 |
| `Punjab Kings` | `PBKS` | `PBKS` | Active | 2021–2026 |
| `Sunrisers Hyderabad` | `SRH` | `SRH` | Active | 2013–2026 |
| `Gujarat Titans` | `GT` | `GT` | Active | 2022–2026 |
| `Lucknow Super Giants` | `LSG` | `LSG` | Active | 2022–2026 |
| `Deccan Chargers` | `DCH` | `DCH` | Defunct (Replaced by SRH) | 2008–2012 |
| `Kochi Tuskers Kerala` | `KTK` | `KTK` | Defunct | 2011 |
| `Pune Warriors India` | `PWI` | `PWI` | Defunct | 2011–2013 |
| `Rising Pune Supergiant` / `Supergiants` | `RPS` | `RPS` | Defunct | 2016–2017 |
| `Gujarat Lions` | `GL` | `GL` | Defunct | 2016–2017 |

> **Important**: `Deccan Chargers` (`DCH`) is kept strictly separate from `Delhi Capitals` (`DC`) and `Sunrisers Hyderabad` (`SRH`) to prevent historical franchise conflation.

---

## 4. Auction Calendar Year vs. IPL Season Mapping

| `ipl_season` | Main Auction Date(s) | `auction_year` (Auction / Retentions) | `currency` | Notes |
|---|---|---|---|---|
| 2008 | 20 Feb & 11 Mar 2008 | 2008 | `USD` | Inaugural mega auction + U-19 draft |
| 2009 | 6 Feb 2009 | 2009 | `USD` | Mini auction |
| 2010 | 19 Jan 2010 | 2010 | `USD` | Mini auction |
| 2011 | 8–9 Jan 2011 | 2011 | `USD` | Mega auction (10 teams) |
| 2012 | 4 Feb 2012 | 2012 | `USD` | Mini auction |
| 2013 | 3 Feb 2013 | 2013 | `USD` | Mini auction |
| 2014 | 12–13 Feb 2014 | 2014 | `INR` | Mega auction; currency switched to INR; RTM introduced |
| 2015 | 16 Feb 2015 | 2015 | `INR` | Mini auction |
| 2016 | 15 Dec 2015 (Draft); 6 Feb 2016 (Auction) | 2015 (Draft), 2016 (Auction) | `INR` | RPS/GL draft held Dec 2015; main auction Feb 2016 |
| 2017 | 20 Feb 2017 | 2017 | `INR` | Mini auction |
| 2018 | 27–28 Jan 2018 | 2018 | `INR` | Mega auction (CSK/RR return) |
| 2019 | 18 Dec 2018 | 2018 (Replacements: 2019) | `INR` | Mini auction held Dec 2018 |
| 2020 | 19 Dec 2019 | 2019 (Replacements: 2020) | `INR` | Mini auction held Dec 2019 |
| 2021 | 18 Feb 2021 | 2021 | `INR` | Mini auction |
| 2022 | 12–13 Feb 2022 | 2022 | `INR` | Mega auction (GT/LSG debut) |
| 2023 | 23 Dec 2022 | 2022 (Replacements: 2023) | `INR` | Mini auction held Dec 2022 |
| 2024 | 19 Dec 2023 | 2023 (Replacements: 2024) | `INR` | Mini auction held Dec 2023 (Dubai) |
| 2025 | 24–25 Nov 2024 | 2024 (Replacements: 2025) | `INR` | Mega auction held Nov 2024 (Jeddah) |
| 2026 | 16 Dec 2025 | 2025 (Replacements: 2026) | `INR` | Mini auction held Dec 2025 (Abu Dhabi) |

---

## 5. Schema: `ipl_auction_missing_records.csv` (`613` rows)

Columns: `ipl_season`, `auction_year`, `player_name`, `player_status`, `team_raw`, `base_price`, `final_price`, `currency`, `issue_type`, `issue_detail`, `source_url`.

`issue_type` codes:
- `MISSING_FINAL_PRICE` (`252`)
- `MISSING_PLAYER_ROLE` (`176`)
- `MISSING_PLAYER_ROLE;MISSING_FINAL_PRICE` (`121`)
- `MISSING_BASE_PRICE` (`27`)
- `MISSING_PLAYER_ROLE;MISSING_BASE_PRICE` (`2`)
- `EXCLUDED_RAW_WITHDRAWN_AS_REPLACEMENT` (`17`)
- `CORRECTED_RAW_10X_PRICE_SCALE` (`14`)
- `CORRECTED_RAW_ROLE` (`2`)
- `CORRECTED_RAW_STATUS` (`2`)
