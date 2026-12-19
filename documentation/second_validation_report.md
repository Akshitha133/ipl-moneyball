# Second Independent Validation Report (`ipl_auction_cleaned.csv`)

**Audit Date:** 2026-12-18  
**Target File:** `ipl_auction_cleaned.csv` (`5,176` rows, unmodified during this audit)  
**Cross-Checked Against:** `ipl_auction_raw.csv` (`341` rows), `ipl_auction_missing_records.csv` (`613` rows), official `iplt20.com` auction JSONs (`2021–2027`), Wikipedia personnel/auction tables (`2008–2026`), `ipl_auction_validation_report.md`, and `ipl_auction_data_dictionary.md`.

---

## Executive Verdict

**Do NOT load `ipl_auction_cleaned.csv` into MySQL without first fixing Confirmed Issue #1 (the `100x` under-scaling of `36` INR `REPLACEMENT` prices in `2019–2026`) and resolving the 2026 calendar-year scope decision (Check 7).**  
All core structural checks — zero exact duplicates, zero unexpected missing teams on non-`UNSOLD` rows, zero `UNSOLD` team/price leakage, `100%` `SOLD`/`RTM` final price completeness, currency segregation (`USD` 2008–2013 vs. `INR` 2014–2026), and `100%` exact squad-size reconciliation across `2021–2026` — **passed**.

---

## Part A: Confirmed Issues (Must Fix Before MySQL Load)

### 1. CRITICAL — 100x Price Scale Bug on `36` INR `REPLACEMENT` Rows (`2019–2026`)
- **Affected rows:** `36` rows in `ipl_auction_cleaned.csv` where `currency = 'INR'` and `base_price` and/or `final_price` is `< 1,000,000` (₹10 lakh — below the minimum IPL contract floor of ₹20 lakh in 2019–2024 and ₹30 lakh in 2025–2026).
- **Breakdown by `ipl_season`:** `2019` (`1`), `2020` (`2`), `2021` (`4`), `2022` (`2`), `2023` (`5`), `2024` (`3`), `2025` (`13`), `2026` (`6`).
- **Root cause:** The Wikipedia parser checked `"lac" in hdr[col].lower()` to convert lakh-denominated tables into rupees (`* 1e5`). Because `"lac"` is a substring of `"replacement"` (`"Replacement player's price"` / `"Replacement player's base price"`), `parse_inr_lakh()` ran on `₹ X crore` strings and multiplied crore numbers by `10^5` instead of `10^7` — scaling every crore-denominated replacement fee down by **100x**.
- **Verified examples:**
  - `2025` `Dewald Brevis` (`CSK`): stored `220,000.0`, Wikipedia source states `₹ 2.2 crore` (`22,000,000.0`).
  - `2025` `Jonny Bairstow` (`MI`): stored `525,000.0`, Wikipedia source states `₹ 5.25 crore` (`52,500,000.0`).
  - `2025` `Mustafizur Rahman` (`DC`): stored `600,000.0`, Wikipedia source states `₹ 6 crore` (`60,000,000.0`).
  - `2024` `Shamar Joseph` (`LSG`): `base_price = 2,000,000.0` (₹20 lakh, correct), `final_price = 300,000.0` (`₹ 3 crore` -> should be `30,000,000.0`).
  - `2026` `Dasun Shanaka` (`RR`): stored `200,000.0`, Wikipedia source states `₹ 2 crore` (`20,000,000.0`).
  - *(Note: `₹ X lakh` values in those same tables were unaffected because `X * 1e5` happens to equal lakhs in rupees.)*

### 2. Missing External Web `source_url` on `154` Rows
- `5,022` rows (`97.02%`) have valid `https://` URLs (`iplt20.com` or `en.wikipedia.org`).
- `154` rows (`2.98%`) have `source_url = "IPL_Auction_Tracker_Collected_Entries_2008_2026.csv"`, which is a local filename rather than a verifiable external URL.
- Additionally, `2` of those `154` rows were reclassified relative to the raw CSV (`2010` `Thisara Perera` changed from `DRAFTED` to `SOLD`; `2013` `Murali Kartik` changed from `SOLD` to `TRADED`), so their `source_url` points to a file whose `status` column disagrees with the cleaned row.

### 3. `source_url` vs. `player_status` Mismatch on `15` Web-Sourced Rows
- **2014 `RTM` (`6` rows):** `Amit Mishra` (`SRH`), `Darren Sammy` (`SRH`), `Faf du Plessis` (`CSK`), `Jacques Kallis` (`KKR`), `Kevin Pietersen` (`DC`), and `Yusuf Pathan` (`KKR`) cite `https://en.wikipedia.org/wiki/List_of_2014_Indian_Premier_League_personnel_changes`, which does **not** carry `[RTM]` tags on those `6` rows (their RTM status was confirmed via external historical records, while Wikipedia explicitly tags only `6` of the `12`).
- **2021 `TRADED` (`3` rows):** `Daniel Sams`, `Harshal Patel`, and `Robin Uthappa` cite `https://www.iplt20.com/auction/2021/teams`, where IPLT20 labels them `retained` (their `TRADED` status came from Wikipedia 2021).
- **2022 `DRAFTED` (`6` rows):** `Hardik Pandya`, `Rashid Khan`, `Shubman Gill`, `KL Rahul`, `Marcus Stoinis`, and `Ravi Bishnoi` cite `https://www.iplt20.com/auction/2022/teams`, where IPLT20 labels them `retained` (their `DRAFTED` status came from Wikipedia 2022).

### 4. Residual Unmerged Player Name Variants (`2` Confirmed Cases) & Dirty `notes` Tokens
- `Francois du Plessis` (`2011`, `SOLD`, `CSK`, `$120,000`) vs. `Faf du Plessis` (`2014–2026`) — same player, two distinct `player_name` strings in SQL `GROUP BY player_name`.
- `Lokesh Rahul` (`2013`, `DRAFTED`, `RCB`) vs. `KL Rahul` (`2015–2026`) — same player, two distinct `player_name` strings.
- Minor artifact in `notes`: `2020` `Mayank Markande` retains Wikipedia direction glyphs (`From Mumbai Indians [↓]` and `From Delhi Capitals [↑]`).

### 5. `2026` Scope Exclusion of the December 16, 2026 IPL 2027 Auction (See Check 7)
- The **TATA IPL 2027 Player Auction** actually occurred on **December 16, 2026** in Goa (`auction_year = 2026`, `ipl_season = 2027`). It is currently **excluded** from `ipl_auction_cleaned.csv` without a dedicated flag or companion table because the pipeline filtered to `ipl_season` `2008–2026` rather than `auction_year` `2008–2026`.

---

## Part B: Potential Issues (Verify or Handle Explicitly in SQL / Modeling)

### 1. Homonymous Players Sharing `(ipl_season, player_name)` Without a `player_id` (`4` Pairs)
In SQL/Pandas, `(ipl_season, player_name)` is **not** a unique player key without `player_id` or `team_normalized`/`player_status`:
- **`2014` `Amit Mishra` (`2` rows):** `RTM` (`SRH`, `₹4.75 Cr`) and `SOLD` (`RR`, `₹10 Lakh`) — two distinct cricketers (India leg-spinner vs. Uttar Pradesh uncapped fast bowler).
- **`2021` `Rohit Sharma` (`2` rows):** `RETAINED` (`MI`, `₹15 Cr`) and `UNSOLD` (`₹20 Lakh`, IPLT20 `id=137`, age `39` in 2021 data) — two distinct players.
- **`2024` `Lalit Yadav` (`2` rows):** `RETAINED` (`DC`, `₹65 Lakh`) and `UNSOLD` (`₹30 Lakh`, IPLT20 `id=58265`, Vidarbha batter) — two distinct players.
- **`2024` `Shashank Singh` (`2` rows):** `SOLD` (`PBKS`, `₹20 Lakh`, IPLT20 `id=59919`) and `UNSOLD` (`₹20 Lakh`, IPLT20 `id=190`) — two distinct players.

### 2. Multi-Transaction Same-Player Rows Within One Season (`104` Additional Pairs)
- **`101` pairs of `REPLACEMENT + UNSOLD`:** Legitimate sequential lifecycle — went unsold in the auction, then signed later as an injury/withdrawal replacement.
- **`1` pair of `SOLD + UNSOLD` (`2008` `Ashwell Prince`):** Went `UNSOLD` in Auction-1, then `SOLD` to `MI` in Auction-2 (`$175,000`). Note that `base_price` on his `UNSOLD` row is `175000.0` (verified from Wikipedia 2008 Auction-1), while `SOLD` in Auction-2 has `base_price = NULL`.
- **`1` pair of `RETAINED + TRADED` (`2019` `Jayant Yadav`):** Retained pre-auction by `DC` (`₹50 Lakh`), then traded post-auction to `MI` (`₹50 Lakh`).
- **`1` pair of `TRADED + TRADED` (`2020` `Mayank Markande`):** Traded twice in 2019 ahead of IPL 2020 (`MI -> DC` in July 2019, then `DC -> RR` in Nov 2019). This is the **only** row pair colliding on `(player_name, auction_year, ipl_season, player_status)` (`1` duplicate under that 4-column key, `0` under the 5-column key including `team_normalized`).

### 3. FX-Derived Uncapped INR Salaries Stored as Non-Round USD (`11` Rows, `2010–2013`)
- `11` domestic uncapped `RETAINED`/`DRAFTED` entries from `ipl_auction_raw.csv` in `2010–2013` have non-round USD amounts (`$8,700`, `$16,400`, `$17,400`, `$22,100`, `$26,200`, `$34,300`, `$66,300`). These reflect historical INR uncapped contracts (₹5–30 lakh) converted into USD at prevailing exchange rates by the upstream tracker.
- Additionally, `4` `2008` Icon players (`Sachin Tendulkar`, `Sourav Ganguly`, `Virender Sehwag`, `Yuvraj Singh`) have non-round thousands (`$1,121,000`, `$1,093,000`, `$834,000`, `$1,064,000`), which are **authentic** (`15%` above each team's highest auction bid per 2008 IPL rules).

### 4. `2010` Retained Players Carrying `base_price` (`8` Rows)
- `8` `RETAINED` CSK players in `2010` (`Albie Morkel`, `Makhaya Ntini`, `Matthew Hayden`, `Michael Hussey`, `Muttiah Muralitharan`, `Parthiv Patel`, `Suresh Raina`, `Thilan Thushara`) preserve `base_price` from `ipl_auction_raw.csv` (carried over from their 2008 auction base prices). In all other seasons (`2011–2026`), `RETAINED` rows have `base_price = NULL`.

### 5. `2008–2013` `DRAFTED` Heterogeneous Subtypes (`192` Pre-2022 Rows)
- `DRAFTED` groups together `2008` Icon players (`5`), `2008` U-19 Draft (`14`), `2008` post-auction direct signings (`86`), `2009–2013` pre/post-auction/uncapped direct signings (`57` across Wiki + Raw CSV), `2016` RPS/GL expansion draft (`10`), and `2022` GT/LSG pre-auction draft (`6`). Analysts wanting to isolate true formal franchise drafts (`2008` U-19/Icon, `2016`, `2022`) from `2008–2013` uncapped direct signings should filter using the `notes` column.

---

## Part C: Detailed Verification Results (Checks 1–9)

### Check 1 & 2 — Source URLs & Duplicates
- **Exact 5-column duplicate check** `(player_name, auction_year, ipl_season, player_status, team_normalized)`: **`0` duplicates**.
- **4-column check** `(player_name, auction_year, ipl_season, player_status)`: **`1` pair** (`2020` `Mayank Markande`, two distinct `TRADED` moves to `DC` and `RR`).
- **Official `iplt20.com` JSON count parity (`2021–2026`):** Exact `1:1` match for every year's `SOLD + RTM` (`57, 204, 80, 72, 182, 77`) and `UNSOLD` (`241, 392, 322, 260, 393, 292`) against the downloaded official JSON payloads.

### Check 3, 4 & 5 — Currency, Scale, `SOLD`/`RTM`, and `UNSOLD` Rules
- **Currency isolation:** `USD` (`628` rows, `2008–2013`) and `INR` (`4,548` rows, `2014–2026`) — **`0` currency mismatches**.
- **`SOLD` (`1,611`) + `RTM` (`39`) = `1,650` rows:** `0` missing `final_price`, `0` non-positive `final_price`, `0` rows where `final_price < base_price`.
- **`UNSOLD` (`1,923` rows):** `0` rows with any assigned `team_raw`, `team_code_raw`, `team_normalized`, or `final_price`.
- **USD scale (`2008–2013`):** `base_price` ranges `$20,000–$1,350,000`; `final_price` ranges `$8,700–$2,400,000`. Minimum `$20,000` (`SOLD`) and `$30,000` (`2008` U-19) are authentic historical tiers.
- **INR scale (`2014–2026`):** `SOLD`, `RTM`, `UNSOLD`, `RETAINED`, `TRADED`, `DRAFTED` all fall strictly within `₹10,00,000` (`1,000,000`) to `₹27,00,00,000` (`270,000,000`). **Only `REPLACEMENT` (`36` rows in `2019–2026`) fails the `< 1,000,000` INR check** due to Confirmed Issue #1.

### Check 6 — `RETAINED`, `REPLACEMENT`, `TRADED`, `DRAFTED` Classification
- **`2021–2026` `TRADED`:** `2021` (`3`), `2022` (`0`), `2023` (`5`), `2024` (`7`), `2025` (`0`), `2026` (`10`) all match Wikipedia transfer tables and official `iplt20.com` squad `traded` flags (`2023, 2024, 2026`).
- **`REPLACEMENT` (`217` rows):** Zero overlap with `SOLD`/`RTM`/`RETAINED`/`TRADED`/`DRAFTED` within the same season (`0` leaked withdrawn squad players).

### Check 7 — Investigation of the `2026` Scope Issue (`auction_year = 2026` vs. `ipl_season = 2027`)
Official `iplt20.com` endpoints (`https://www.iplt20.com/auction/2027` and `/api/bff/auction/2027/{teams,sold,unsold,squad}`) confirm that the **TATA IPL 2027 Mini-Auction** was held on **December 16, 2026** in Goa:
- **Status:** `completed`
- **Official counts:** `68` `SOLD` (₹223.25 crore spent; top buy `Matheesha Pathirana` to `MI` for `₹28 crore`, `Sonny Baker` to `DC` for `₹24 crore`), `0` `RTM`, `227` `UNSOLD`, `166` `RETAINED`, and `15` `TRADED` (`476` pre-season/auction records total).
- **Why it is currently excluded:** `ipl_auction_cleaned.csv` scopes the project to **IPL Seasons 2008–2026** (`ipl_season <= 2026`). Therefore, `auction_year = 2026` in `ipl_auction_cleaned.csv` currently contains only the `24` March–May 2026 in-season `REPLACEMENT` signings for IPL 2026.
- **Recommendation:**
  - If your SQL/Power BI project analyzes **IPL Seasons 2008–2026** (to match franchise performance across completed/2026 seasons), **keep it excluded** (or stage it in a separate `ipl_2027_auction_staging` table) because IPL 2027 match performance does not exist yet on 2026-12-18 (`NULL` ROI/performance join).
  - If your SQL project strictly requires **every auction held in calendar years 2008–2026**, **append the `476` official IPL 2027 records** with `auction_year = 2026` and `ipl_season = 2027`, and add a `season_played_flag` so performance joins filter `ipl_season <= 2026` while auction-spend analyses include `auction_year = 2026`.

### Check 8 — Exact Reconciliation Against CSVs & Prior Reports
Recomputing all counts directly from `ipl_auction_cleaned.csv`, `ipl_auction_raw.csv`, and `ipl_auction_missing_records.csv`:
- **CSV row counts:** `ipl_auction_raw.csv = 341`, `ipl_auction_cleaned.csv = 5,176`, `ipl_auction_missing_records.csv = 613` (`578` cleaned-row attribute gaps + `35` raw-input audit entries) — **100% reconciled**.
- **Status counts:** `UNSOLD = 1,923`, `SOLD = 1,611`, `RETAINED = 1,106`, `REPLACEMENT = 217`, `DRAFTED = 198`, `TRADED = 82`, `RTM = 39` (`sum = 5,176`) — **100% reconciled**.
- **Missing column counts:** `player_role = 300`, `base_price = 1,530`, `final_price = 2,296`, `team_* = 1,923`, `nationality = 967`, `notes = 4,511`, `0` missing on all key columns — **100% reconciled** with `ipl_auction_validation_report.md` and `ipl_auction_data_dictionary.md`.

### Check 9 — Uniqueness of Auction vs. Squad Transactions
- For every official season **`2021–2026`**, summing `RETAINED + TRADED + DRAFTED + SOLD + RTM` in `ipl_auction_cleaned.csv` matches the official `iplt20.com` `teams.json` `totalPlayers` count **for every single franchise with 0 discrepancies**:
  - `2021`: `196` vs. `196` (`0` team diffs)
  - `2022`: `237` vs. `237` (`0` team diffs)
  - `2023`: `243` vs. `243` (`0` team diffs)
  - `2024`: `245` vs. `245` (`0` team diffs)
  - `2025`: `228` vs. `228` (`0` team diffs)
  - `2026`: `250` vs. `250` (`0` team diffs)
- Across **all 19 seasons (`2008–2026`)**, there are **`0` overlaps** between pre-auction squad entries (`RETAINED`, `TRADED`, `DRAFTED`) and auction-day acquisitions (`SOLD`, `RTM`).

---

## Part D: Unresolved Questions (Require Domain / Source Decisions)

1. **2026 Calendar Year Scope Decision:** Should the December 16, 2026 IPL 2027 auction (`476` official records) be added to `ipl_auction_cleaned.csv` with `auction_year = 2026, ipl_season = 2027`, or kept out of the 2008–2026 season dataset?
2. **13th RTM in IPL 2014:** Official 2014 summaries report `13` RTM cards used, including `2` by Kings XI Punjab (`Parvinder Awana` confirmed; 1 remaining between `Shaun Marsh` and `Mandeep Singh`). Primary records reviewed did not unambiguously confirm which of the two used the 13th RTM card.
3. **2009–2020 `UNSOLD` & Non-Mega `RETAINED` Gaps:** Full official `UNSOLD` pools (`2009–2020`) and full team `RETAINED` rosters (`2009–2010`, `2012–2013`, `2015–2017`) remain unavailable in machine-readable `iplt20.com` archives.
4. **Canonical `player_id` Key:** Because homonymous players (`Amit Mishra`, `Rohit Sharma`, `Lalit Yadav`, `Shashank Singh`) collide on `(ipl_season, player_name)`, should a surrogate/Cricviz `player_id` column be added before MySQL ingestion?
5. **External URL Citation for `154` Raw Tracker Rows:** Should the `154` rows citing `IPL_Auction_Tracker_Collected_Entries_2008_2026.csv` retain that provenance label or be individually matched to historical ESPNcricinfo/Cricbuzz squad pages?
