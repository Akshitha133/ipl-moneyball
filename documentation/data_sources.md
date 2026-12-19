# IPL Moneyball (2008–2026) — Data Sources & Provenance

## 1. Source Hierarchy

Records were consolidated using a strict reliability hierarchy (preferring primary BCCI/IPL records first, then verified Wikipedia personnel & auction ledgers backed by ESPNcricinfo/Cricbuzz citations, and finally unique verified entries from the provided raw CSV):

1. **Priority 1 — Official IPL / BCCI Auction Archive (`iplt20.com`)**:
   - Used for all `SOLD`, `RTM` (2025), `UNSOLD`, `RETAINED`, and `TRADED` (2023, 2024, 2026) records across **IPL Seasons 2021–2026** via the official `iplt20.com` auction pages and underlying `/api/bff/auction/{season}/{sold,unsold,teams,squad}` JSON endpoints.
2. **Priority 2 — Wikipedia IPL Auctions & Personnel Changes (`en.wikipedia.org`)**:
   - Used for **IPL Seasons 2008–2020** (`SOLD`, `RTM` 2014 & 2018, `RETAINED`, `DRAFTED`, `TRADED`, `REPLACEMENT`, `2008 UNSOLD`), **2021–2026 `REPLACEMENT` signings**, `2021` `TRADED` classification (`Daniel Sams`, `Harshal Patel`, `Robin Uthappa`), and `2022` `DRAFTED` classification for Gujarat Titans and Lucknow Super Giants.
3. **Priority 3 — Provided Raw Input & Role Enrichment**:
   - `IPL_Auction_Tracker_Collected_Entries_2008_2026.csv` (`ipl_auction_raw.csv`): preserved unique `RETAINED`/`DRAFTED`/`REPLACEMENT` records in `2009–2013` & `2015–2017`, `Thisara Perera` (`2010`), `Murali Kartik` (`2013`), and partial `UNSOLD` records in `2018–2020` (with 2018 10x price scale corrected).
   - `outside-edge/ipl_auction` (`IPLPlayerAuctionData.csv`, derived from historical IPLT20 auction archives for `2013–2022`): used **solely** for `player_role` enrichment on verified `(ipl_season, player_name)` matches (no unverified external price/manual files were imported).

---

## 2. Sources Used Per IPL Season (2008–2026)

| IPL Season | Primary Source(s) | Exact URL(s) | Coverage & Notes |
|---|---|---|---|
| **2008** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2008_Indian_Premier_League_auctions_and_personnel_signings` | Sold, Unsold (Auction-1/2/U19), Icon & U19 Draft, Post-auction Signings, Replacements |
| **2009** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2009_Indian_Premier_League_personnel_changes` | Sold, Trades, Pre/Post-auction Signings, Re-signings/Retained (partial; full unsold pool unavailable) |
| **2010** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2010_Indian_Premier_League_personnel_changes` | Sold (incl. Thisara Perera), U19 Draft, Trades, Replacement, Retained (partial; full unsold pool unavailable) |
| **2011** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2011_Indian_Premier_League_personnel_changes` | Mega auction Sold, Retained, Replacements, Drafted uncapped signings (full unsold pool unavailable) |
| **2012** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2012_Indian_Premier_League_personnel_changes` | Sold, Trades, Replacements, Retained/Drafted (partial; full unsold pool unavailable) |
| **2013** | Wikipedia + Raw CSV + Role Enrichment | `https://en.wikipedia.org/wiki/List_of_2013_Indian_Premier_League_personnel_changes` | Sold, Trades (incl. Murali Kartik), Direct Signings, Retained (partial; full unsold pool unavailable) |
| **2014** | Wikipedia + Role Enrichment | `https://en.wikipedia.org/wiki/List_of_2014_Indian_Premier_League_personnel_changes` | Mega auction Sold, 12 verified RTMs (1 remaining KXIP RTM unconfirmed), Retained, Replacements (full unsold pool unavailable) |
| **2015** | Wikipedia + Raw CSV + Role Enrichment | `https://en.wikipedia.org/wiki/List_of_2015_Indian_Premier_League_personnel_changes` | Sold, Trades, Replacements, Retained (partial; full unsold pool unavailable) |
| **2016** | Wikipedia + Raw CSV + Role Enrichment | `https://en.wikipedia.org/wiki/List_of_2016_Indian_Premier_League_personnel_changes` | Sold, RPS/GL Expansion Draft (Dec 2015), Trades, Replacements, Retained (partial; full unsold pool unavailable) |
| **2017** | Wikipedia + Raw CSV + Role Enrichment | `https://en.wikipedia.org/wiki/List_of_2017_Indian_Premier_League_personnel_changes` | Sold, Trades, Replacements, Retained (partial; full unsold pool unavailable) |
| **2018** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2018_Indian_Premier_League_personnel_changes` | Mega auction Sold, all 19 RTMs, Retained, Replacements, 4 Unsold (partial) |
| **2019** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2019_Indian_Premier_League_personnel_changes` | Sold (Dec 2018), Retained, Trades, Replacements, 1 Unsold (partial) |
| **2020** | Wikipedia + Raw CSV | `https://en.wikipedia.org/wiki/List_of_2020_Indian_Premier_League_personnel_changes` | Sold (Dec 2019), Retained, Trades, Replacements, 3 Unsold (partial) |
| **2021** | Official IPLT20 + Wikipedia | `https://www.iplt20.com/auction/2021` · `https://en.wikipedia.org/wiki/List_of_2021_Indian_Premier_League_personnel_changes` | Complete official Sold (57), Unsold (241), Retained (136), Traded (3), Replacements (27) |
| **2022** | Official IPLT20 + Wikipedia | `https://www.iplt20.com/auction/2022` · `https://en.wikipedia.org/wiki/List_of_2022_Indian_Premier_League_personnel_changes` | Complete official Mega Auction Sold (204), Unsold (392), Retained (27), GT/LSG Drafted (6), Replacements (11) |
| **2023** | Official IPLT20 + Wikipedia | `https://www.iplt20.com/auction/2023` · `https://en.wikipedia.org/wiki/List_of_2023_Indian_Premier_League_personnel_changes` | Complete official Sold (80, Dec 2022), Unsold (322), Retained (158), Traded (5), Replacements (21) |
| **2024** | Official IPLT20 + Wikipedia | `https://www.iplt20.com/auction/2024` · `https://en.wikipedia.org/wiki/List_of_2024_Indian_Premier_League_personnel_changes` | Complete official Sold (72, Dec 2023), Unsold (260), Retained (166), Traded (7), Replacements (18) |
| **2025** | Official IPLT20 + Wikipedia | `https://www.iplt20.com/auction/2025` · `https://en.wikipedia.org/wiki/List_of_2025_Indian_Premier_League_personnel_changes` | Complete official Mega Auction Sold (174, Nov 2024), RTM (8), Unsold (393), Retained (46), Replacements (27) |
| **2026** | Official IPLT20 + Wikipedia | `https://www.iplt20.com/auction/2026` · `https://en.wikipedia.org/wiki/List_of_2026_Indian_Premier_League_personnel_changes` | Complete official Sold (77, Dec 2025), Unsold (292), Retained (163), Traded (10), Replacements (24, Mar–May 2026) |

---

## 3. Secondary Verification References

- **Cricbuzz & Indian Cricket News Archives** (used to cross-verify 2014 RTM allocations, 2010 Thisara Perera auction bid, 2013 Murali Kartik trade, and 2024–2026 headline auction totals):
  - `https://www.cricbuzz.com` (IPL auction series trackers)
  - `https://www.iplt20.com/auction/2021` through `https://www.iplt20.com/auction/2026`
- **Role Cross-Check Dataset**:
  - `https://github.com/outside-edge/ipl_auction/blob/master/data/acquisitions/sources/kaggle/iplauctiondata/IPLPlayerAuctionData.csv` (used strictly for `player_role` matching on 2013–2020 auction buys; note that `outside-edge`'s manual 2009/2010 CSVs were found to contain errors and were **not** used).
