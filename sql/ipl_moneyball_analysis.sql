
/*
============================================================
PROJECT: IPL MONEYBALL
TITLE: Auction Intelligence & Franchise Performance Analysis
PERIOD: 2008–2026
DATABASE: ipl_moneyball
DBMS: MySQL 9.7

PROJECT OBJECTIVE:
Analyze IPL auction transactions, franchise spending,
player acquisition patterns, bidding premiums, nationality
trends and repeated unsold outcomes.

DATASET:
5,652 transaction records
1,800 unique players
3 auction events
15 franchise/team records

IMPORTANT METHODOLOGY:
1. Auction year and IPL season are different dimensions.
2. USD and INR values must not be aggregated together.
3. NULL prices must not be treated as zero.
4. Retained and traded values are not fresh auction spending.
5. Repeatedly unsold means UNSOLD in at least 3 distinct
   auction years.
6. Findings describe auction activity, not on-field
   player performance.

============================================================
*/

USE ipl_moneyball;


/* =========================================================
   SECTION 1: DATABASE OVERVIEW
   ========================================================= */


/* 1.1 Total transaction and player counts */

SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT player_id) AS unique_players,
    COUNT(DISTINCT auction_year) AS auction_years,
    COUNT(DISTINCT event_code) AS auction_events
FROM auction_transactions;


/* 1.2 Transaction status distribution */

SELECT
    player_status,
    COUNT(*) AS total_records,
    COUNT(DISTINCT player_id) AS unique_players
FROM auction_transactions
GROUP BY player_status
ORDER BY total_records DESC;


/* 1.3 Verification status distribution */

SELECT
    verification_status,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM auction_transactions),
        2
    ) AS percentage
FROM auction_transactions
GROUP BY verification_status
ORDER BY total_records DESC;


/* 1.4 Auction event distribution */

SELECT
    event_code,
    COUNT(*) AS total_records,
    COUNT(DISTINCT player_id) AS unique_players
FROM auction_transactions
GROUP BY event_code
ORDER BY event_code;


/* =========================================================
   END OF SECTION 1
   ========================================================= */

/* =========================================================
   SECTION 2: HISTORICAL FRANCHISE SPENDING
   ========================================================= */


/* 2.1 Total franchise spending by currency

   Includes SOLD, REPLACEMENT, DRAFTED and RTM records.
   Excludes RETAINED and TRADED records.
   INR and USD are reported separately.
*/

SELECT
    t.team_name,
    a.currency,
    COUNT(*) AS transaction_records,
    COUNT(DISTINCT a.player_id) AS unique_players,
    ROUND(SUM(a.final_price) / 10000000, 2) AS total_spending,
    ROUND(AVG(a.final_price) / 10000000, 2) AS average_price
FROM auction_transactions a
JOIN teams t
    ON a.team_code = t.team_code
WHERE a.player_status IN (
    'SOLD',
    'REPLACEMENT',
    'DRAFTED',
    'RTM'
)
AND a.final_price IS NOT NULL
GROUP BY
    t.team_name,
    a.currency
ORDER BY
    a.currency,
    total_spending DESC;


/* 2.2 Year-wise franchise spending

   Auction year = year the auction transaction occurred.
   IPL season = season the transaction relates to.
*/

SELECT
    a.auction_year,
    a.ipl_season,
    a.event_code,
    t.team_name,
    a.currency,
    COUNT(DISTINCT a.player_id) AS unique_players,
    ROUND(SUM(a.final_price), 2) AS total_spending
FROM auction_transactions a
JOIN teams t
    ON a.team_code = t.team_code
WHERE a.player_status IN (
    'SOLD',
    'REPLACEMENT',
    'DRAFTED',
    'RTM'
)
AND a.final_price IS NOT NULL
GROUP BY
    a.auction_year,
    a.ipl_season,
    a.event_code,
    t.team_name,
    a.currency
ORDER BY
    a.auction_year,
    a.event_code,
    total_spending DESC;


/* =========================================================
   END OF SECTION 2
   ========================================================= */

/* =========================================================
   SECTION 3: TOP-SPENDING FRANCHISE BY AUCTION EVENT
   ========================================================= */


/* 3.1 Rank franchises by spending within each
       auction year, event and currency.

   RANK() preserves ties.
*/

WITH franchise_spending AS (
    SELECT
        a.auction_year,
        a.event_code,
        a.currency,
        t.team_name,
        SUM(a.final_price) AS total_spending
    FROM auction_transactions a
    JOIN teams t
        ON a.team_code = t.team_code
    WHERE a.player_status IN (
        'SOLD',
        'REPLACEMENT',
        'DRAFTED',
        'RTM'
    )
    AND a.final_price IS NOT NULL
    GROUP BY
        a.auction_year,
        a.event_code,
        a.currency,
        t.team_name
),

ranked_franchises AS (
    SELECT
        auction_year,
        event_code,
        currency,
        team_name,
        total_spending,
        RANK() OVER (
            PARTITION BY
                auction_year,
                event_code,
                currency
            ORDER BY total_spending DESC
        ) AS spending_rank
    FROM franchise_spending
)


SELECT
    auction_year,
    event_code,
    currency,
    team_name,

    ROUND(
        CASE
            WHEN currency = 'INR'
                THEN total_spending / 10000000
            ELSE total_spending
        END, 2
    ) AS total_spending,

    spending_rank

FROM ranked_franchises
WHERE spending_rank = 1
ORDER BY auction_year, event_code;


/* =========================================================
   END OF SECTION 3
   ========================================================= */

/* =========================================================
   SECTION 4: FRANCHISE SPENDING BY PLAYER ROLE
   ========================================================= */


/* 4.1 Analyze franchise spending across player roles

   Includes SOLD, REPLACEMENT, DRAFTED and RTM records.
   Currency is kept separate.
*/


SELECT
    t.team_name,
    a.currency,
    a.player_role,
    COUNT(DISTINCT a.player_id) AS unique_players,
    COUNT(*) AS transaction_records,

    ROUND(
        CASE
            WHEN a.currency = 'INR'
                THEN SUM(a.final_price) / 10000000
            ELSE SUM(a.final_price)
        END, 2
    ) AS total_spending,

    ROUND(
        CASE
            WHEN a.currency = 'INR'
                THEN AVG(a.final_price) / 10000000
            ELSE AVG(a.final_price)
        END, 2
    ) AS average_price

FROM auction_transactions a
JOIN teams t
    ON a.team_code = t.team_code
WHERE a.player_status IN (
    'SOLD',
    'REPLACEMENT',
    'DRAFTED',
    'RTM'
)
AND a.final_price IS NOT NULL
GROUP BY
    t.team_name,
    a.currency,
    a.player_role
ORDER BY
    a.currency,
    t.team_name,
    total_spending DESC;


/* =========================================================
   END OF SECTION 4
   ========================================================= */

/* =========================================================
   SECTION 5: TOP 15 MOST EXPENSIVE IPL AUCTION PURCHASES
   ========================================================= */


/* 5.1 Identify the highest-priced SOLD players in INR */

SELECT
    p.player_name,
    a.auction_year,
    a.ipl_season,
    t.team_name,
    a.player_role,
    ROUND(a.base_price / 10000000, 2) AS base_price_cr,
    ROUND(a.final_price / 10000000, 2) AS final_price_cr,
    a.currency,
    a.verification_status

FROM auction_transactions a

JOIN players p
    ON a.player_id = p.player_id

LEFT JOIN teams t
    ON a.team_code = t.team_code

WHERE a.player_status = 'SOLD'
  AND a.currency = 'INR'
  AND a.final_price IS NOT NULL

ORDER BY a.final_price DESC

LIMIT 15;


/* =========================================================
   END OF SECTION 5
   ========================================================= */

/
/* =========================================================
   SECTION 6: PLAYER BIDDING PREMIUM
   ========================================================= */


/* 6.1 Identify players purchased at the highest
       multiples of their base prices.

   Only SOLD INR transactions are included.
   Prices are displayed in INR Crores.
*/

SELECT
    p.player_name,
    a.auction_year,
    a.ipl_season,
    t.team_name,
    a.player_role,

    ROUND(a.base_price / 10000000, 2) AS base_price_cr,
    ROUND(a.final_price / 10000000, 2) AS final_price_cr,

    ROUND(
        a.final_price / NULLIF(a.base_price, 0),
        2
    ) AS price_multiple,

    ROUND(
        (
            (a.final_price - a.base_price)
            / NULLIF(a.base_price, 0)
        ) * 100,
        2
    ) AS premium_percentage

FROM auction_transactions a

JOIN players p
    ON a.player_id = p.player_id

LEFT JOIN teams t
    ON a.team_code = t.team_code

WHERE a.player_status = 'SOLD'
  AND a.currency = 'INR'
  AND a.base_price > 0
  AND a.final_price IS NOT NULL

ORDER BY price_multiple DESC

LIMIT 15;


/* =========================================================
   END OF SECTION 6
   ========================================================= */
  
/* =========================================================
   SECTION 7: FRANCHISE BIDDING STRATEGY
   ========================================================= */


/* 7.1 Compare franchise bidding premiums

   SOLD transactions only.
   INR and USD are reported separately.
   INR premium spending is displayed in Crores.
   USD premium spending remains in US Dollars.

   Averages are transaction-weighted, not
   unique-player-weighted.
*/

SELECT
    t.team_name,
    a.currency,

    COUNT(*) AS sold_transactions,

    COUNT(DISTINCT a.player_id) AS unique_players,

    ROUND(
        AVG(a.final_price / NULLIF(a.base_price, 0)),
        2
    ) AS average_price_multiple,

    ROUND(
        AVG(
            (a.final_price - a.base_price)
            / NULLIF(a.base_price, 0) * 100
        ),
        2
    ) AS average_premium_percentage,

    ROUND(
        CASE
            WHEN a.currency = 'INR'
                THEN SUM(a.final_price - a.base_price) / 10000000
            ELSE SUM(a.final_price - a.base_price)
        END,
        2
    ) AS total_premium_spending

FROM auction_transactions a

JOIN teams t
    ON a.team_code = t.team_code

WHERE a.player_status = 'SOLD'
  AND a.base_price > 0
  AND a.final_price IS NOT NULL

GROUP BY
    t.team_name,
    a.currency

ORDER BY
    a.currency,
    average_price_multiple DESC;


/* =========================================================
   END OF SECTION 7
   ========================================================= */


/* =========================================================
   SECTION 8: YEAR-WISE FRANCHISE BIDDING ANALYSIS
   ========================================================= */


/* 8.1 Analyze franchise bidding premiums by auction event

   Includes SOLD transactions only.
   Currency is kept separate.
   INR premium spending is displayed in Crores.
   USD premium spending remains in US Dollars.
   Averages are transaction-weighted.
*/

SELECT
    a.auction_year,
    a.ipl_season,
    a.event_code,
    t.team_name,
    a.currency,

    COUNT(*) AS sold_transactions,

    COUNT(DISTINCT a.player_id) AS unique_players,

    ROUND(
        AVG(a.final_price / NULLIF(a.base_price, 0)),
        2
    ) AS average_price_multiple,

    ROUND(
        AVG(
            (a.final_price - a.base_price)
            / NULLIF(a.base_price, 0) * 100
        ),
        2
    ) AS average_premium_percentage,

    ROUND(
        CASE
            WHEN a.currency = 'INR'
                THEN SUM(a.final_price - a.base_price) / 10000000
            ELSE SUM(a.final_price - a.base_price)
        END,
        2
    ) AS total_premium_spending

FROM auction_transactions a

JOIN teams t
    ON a.team_code = t.team_code

WHERE a.player_status = 'SOLD'
  AND a.base_price > 0
  AND a.final_price IS NOT NULL

GROUP BY
    a.auction_year,
    a.ipl_season,
    a.event_code,
    t.team_name,
    a.currency

ORDER BY
    a.auction_year,
    a.event_code,
    average_price_multiple DESC;


/* =========================================================
   END OF SECTION 8
   ========================================================= */


/* =========================================================
   SECTION 9: REPEATEDLY UNSOLD PLAYER ANALYSIS
   ========================================================= */


/* 9.1 Identify players repeatedly unsold
       across at least 3 distinct auction years.
*/

WITH unsold_history AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
    HAVING COUNT(DISTINCT auction_year) >= 3
)

SELECT
    p.player_name,
    n.standardized_nationality,
    u.unsold_years
FROM unsold_history u
JOIN players p
    ON u.player_id = p.player_id
LEFT JOIN player_nationality_mapping n
    ON u.player_id = n.player_id
ORDER BY
    u.unsold_years DESC,
    p.player_name;


/* 9.2 Distribution of repeatedly unsold players
       by number of distinct unsold auction years.
*/

WITH unsold_history AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
    HAVING COUNT(DISTINCT auction_year) >= 3
)

SELECT
    unsold_years,
    COUNT(*) AS total_players
FROM unsold_history
GROUP BY unsold_years
ORDER BY unsold_years DESC;


/* =========================================================
   END OF SECTION 9
   ========================================================= */

/* =========================================================
   SECTION 10: REPEATEDLY UNSOLD PLAYERS BY NATIONALITY
   ========================================================= */


/* 10.1 Compare repeated-unsold rates by nationality.

   Denominator: all players with at least one UNSOLD record.
   Repeatedly unsold: UNSOLD in at least 3 distinct auction years.
*/

WITH player_unsold AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
),

player_categories AS (
    SELECT
        u.player_id,
        u.unsold_years,
        COALESCE(
            n.standardized_nationality,
            'Unknown'
        ) AS nationality
    FROM player_unsold u
    LEFT JOIN player_nationality_mapping n
        ON u.player_id = n.player_id
)

SELECT
    nationality,
    COUNT(*) AS total_players_with_unsold,

    SUM(
        CASE
            WHEN unsold_years >= 3 THEN 1
            ELSE 0
        END
    ) AS repeatedly_unsold_players,

    ROUND(
        SUM(
            CASE
                WHEN unsold_years >= 3 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS repeated_unsold_percentage

FROM player_categories
GROUP BY nationality
ORDER BY repeated_unsold_percentage DESC;


/* 10.2 Compare Indian, overseas and unknown categories.

   Unspecified Overseas is included in Overseas.
   Missing nationality is classified as Unknown.
*/

WITH player_unsold AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
),

player_categories AS (
    SELECT
        u.player_id,
        u.unsold_years,

        CASE
            WHEN n.standardized_nationality = 'India'
                THEN 'Indian'
            WHEN n.standardized_nationality IS NULL
                THEN 'Unknown'
            ELSE 'Overseas'
        END AS player_category

    FROM player_unsold u
    LEFT JOIN player_nationality_mapping n
        ON u.player_id = n.player_id
)

SELECT
    player_category,
    COUNT(*) AS total_players_with_unsold,

    SUM(
        CASE
            WHEN unsold_years >= 3 THEN 1
            ELSE 0
        END
    ) AS repeatedly_unsold_players,

    ROUND(
        SUM(
            CASE
                WHEN unsold_years >= 3 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS repeated_unsold_percentage

FROM player_categories
GROUP BY player_category
ORDER BY repeated_unsold_percentage DESC;


/* =========================================================
   END OF SECTION 10
   ========================================================= */



/* =========================================================
   SECTION 11: REPEATEDLY UNSOLD BY PLAYER ROLE
   AND NATIONALITY
   ========================================================= */


/* 11.1 Analyze repeated-unsold patterns by role
       and nationality.

   Repeatedly unsold = UNSOLD in at least 3 distinct
   auction years.

   Role is represented by MAX(player_role) across
   each player's transaction history. MAX() selects
   the alphabetically greatest non-NULL role, not
   necessarily the latest or primary role.

   Nationality categories:
   Indian, Overseas and Unknown.
*/

WITH player_unsold AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
),

player_details AS (
    SELECT
        u.player_id,
        u.unsold_years,
        MAX(a.player_role) AS player_role,

        CASE
            WHEN n.standardized_nationality = 'India'
                THEN 'Indian'
            WHEN n.standardized_nationality IS NULL
                THEN 'Unknown'
            ELSE 'Overseas'
        END AS player_category

    FROM player_unsold u

    JOIN auction_transactions a
        ON u.player_id = a.player_id

    LEFT JOIN player_nationality_mapping n
        ON u.player_id = n.player_id

    GROUP BY
        u.player_id,
        u.unsold_years,
        n.standardized_nationality
)

SELECT
    player_role,
    player_category,
    COUNT(*) AS total_players_with_unsold,

    SUM(
        CASE
            WHEN unsold_years >= 3 THEN 1
            ELSE 0
        END
    ) AS repeatedly_unsold_players,

    ROUND(
        SUM(
            CASE
                WHEN unsold_years >= 3 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS repeated_unsold_percentage

FROM player_details

GROUP BY
    player_role,
    player_category

ORDER BY
    repeated_unsold_percentage DESC;


/* =========================================================
   END OF SECTION 11
   ========================================================= */



/* =========================================================
   SECTION 12: CONSECUTIVE UNSOLD AUCTION YEAR ANALYSIS
   ========================================================= */


/* 12.1 Identify gaps between consecutive unsold years.

   Fully consecutive: every unsold auction year follows
   the previous unsold auction year by exactly one year.

   Partially consecutive: at least one consecutive gap,
   but not all gaps are consecutive.

   No consecutive years: no adjacent unsold auction years.
*/

WITH unsold_years AS (
    SELECT DISTINCT
        player_id,
        auction_year
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
),

year_comparison AS (
    SELECT
        player_id,
        auction_year,
        LAG(auction_year) OVER (
            PARTITION BY player_id
            ORDER BY auction_year
        ) AS previous_unsold_year
    FROM unsold_years
),

player_patterns AS (
    SELECT
        player_id,
        COUNT(*) AS unsold_years,

        SUM(
            CASE
                WHEN auction_year - previous_unsold_year = 1
                    THEN 1
                ELSE 0
            END
        ) AS consecutive_year_gaps

    FROM year_comparison
    GROUP BY player_id
    HAVING COUNT(*) >= 3
)

SELECT
    p.player_name,
    pp.unsold_years,
    pp.consecutive_year_gaps,

    CASE
        WHEN pp.consecutive_year_gaps = pp.unsold_years - 1
            THEN 'Fully consecutive'
        WHEN pp.consecutive_year_gaps > 0
            THEN 'Partially consecutive'
        ELSE 'No consecutive years'
    END AS unsold_pattern

FROM player_patterns pp

JOIN players p
    ON pp.player_id = p.player_id

ORDER BY
    pp.unsold_years DESC,
    pp.consecutive_year_gaps DESC;


/* 12.2 Overall distribution of unsold patterns */

WITH unsold_years AS (
    SELECT DISTINCT
        player_id,
        auction_year
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
),

year_comparison AS (
    SELECT
        player_id,
        auction_year,
        LAG(auction_year) OVER (
            PARTITION BY player_id
            ORDER BY auction_year
        ) AS previous_unsold_year
    FROM unsold_years
),

player_patterns AS (
    SELECT
        player_id,
        COUNT(*) AS unsold_years,

        SUM(
            CASE
                WHEN auction_year - previous_unsold_year = 1
                    THEN 1
                ELSE 0
            END
        ) AS consecutive_year_gaps

    FROM year_comparison
    GROUP BY player_id
    HAVING COUNT(*) >= 3
)

SELECT
    CASE
        WHEN consecutive_year_gaps = unsold_years - 1
            THEN 'Fully consecutive'
        WHEN consecutive_year_gaps > 0
            THEN 'Partially consecutive'
        ELSE 'No consecutive years'
    END AS unsold_pattern,

    COUNT(*) AS total_players,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage

FROM player_patterns

GROUP BY unsold_pattern

ORDER BY total_players DESC;


/* =========================================================
   END OF SECTION 12
   ========================================================= */



/* =========================================================
   SECTION 13: PURCHASE HISTORY OF REPEATEDLY UNSOLD PLAYERS
   ========================================================= */


/* 13.1 Classify repeatedly unsold players by SOLD history.

   Repeatedly unsold = UNSOLD in at least 3 distinct
   auction years.

   Previously Sold = at least one SOLD transaction
   anywhere in the player's recorded history.

   Never Sold = no recorded SOLD transaction.
   This does not exclude retained, traded or replacement
   records.
*/

WITH unsold_history AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
    HAVING COUNT(DISTINCT auction_year) >= 3
),

purchase_history AS (
    SELECT
        u.player_id,
        u.unsold_years,

        CASE
            WHEN SUM(
                CASE
                    WHEN a.player_status = 'SOLD'
                        THEN 1
                    ELSE 0
                END
            ) > 0
                THEN 'Previously Sold'
            ELSE 'Never Sold'
        END AS purchase_category

    FROM unsold_history u

    JOIN auction_transactions a
        ON u.player_id = a.player_id

    GROUP BY
        u.player_id,
        u.unsold_years
)

SELECT
    purchase_category,
    COUNT(*) AS total_players,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage

FROM purchase_history

GROUP BY purchase_category

ORDER BY total_players DESC;


/* 13.2 Analyze transaction outcomes for both groups */

WITH unsold_history AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
    HAVING COUNT(DISTINCT auction_year) >= 3
),

purchase_history AS (
    SELECT
        u.player_id,

        CASE
            WHEN SUM(
                CASE
                    WHEN a.player_status = 'SOLD'
                        THEN 1
                    ELSE 0
                END
            ) > 0
                THEN 'Previously Sold'
            ELSE 'Never Sold'
        END AS purchase_category

    FROM unsold_history u

    JOIN auction_transactions a
        ON u.player_id = a.player_id

    GROUP BY u.player_id
)

SELECT
    ph.purchase_category,
    a.player_status,
    COUNT(*) AS transaction_records,
    COUNT(DISTINCT a.player_id) AS unique_players

FROM purchase_history ph

JOIN auction_transactions a
    ON ph.player_id = a.player_id

GROUP BY
    ph.purchase_category,
    a.player_status

ORDER BY
    ph.purchase_category,
    transaction_records DESC;


/* =========================================================
   END OF SECTION 13
   ========================================================= */



/* =========================================================
   SECTION 14: REPEATEDLY UNSOLD PLAYERS — 2027 AUCTION
   ========================================================= */


/* 14.1 Latest auction outcome of repeatedly unsold players

   Repeatedly unsold = UNSOLD in at least 3 distinct
   historical auction years.

   Latest outcome refers to the December 2026
   IPL 2027 auction event.

   Base prices are displayed in INR Crores.
*/

WITH unsold_history AS (
    SELECT
        player_id,
        COUNT(DISTINCT auction_year) AS historical_unsold_years
    FROM auction_transactions
    WHERE player_status = 'UNSOLD'
    GROUP BY player_id
    HAVING COUNT(DISTINCT auction_year) >= 3
),

latest_outcomes AS (
    SELECT
        u.player_id,
        u.historical_unsold_years,
        a.player_status,
        a.base_price
    FROM unsold_history u

    LEFT JOIN auction_transactions a
        ON u.player_id = a.player_id
       AND a.event_code = 'IPL_2027_AUCTION_DEC_2026'
)

SELECT
    CASE
        WHEN player_status IS NULL
            THEN 'No auction record'
        WHEN player_status = 'UNSOLD'
            THEN 'Unsold again'
        WHEN player_status = 'RETAINED'
            THEN 'Retained'
        WHEN player_status = 'SOLD'
            THEN 'Purchased'
        ELSE player_status
    END AS latest_outcome,

    COUNT(DISTINCT player_id) AS total_players,

    ROUND(
        AVG(historical_unsold_years),
        2
    ) AS avg_historical_unsold_years,

    ROUND(
        AVG(base_price) / 10000000,
        2
    ) AS avg_base_price_cr

FROM latest_outcomes

GROUP BY latest_outcome

ORDER BY total_players DESC;


/* =========================================================
   END OF SECTION 14
   ========================================================= */



/* =========================================================
   SECTION 15: IPL 2027 AUCTION — FRANCHISE SPENDING
   ========================================================= */


/* 15.1 Franchise-wise fresh auction spending

   SOLD transactions only.
   All prices are displayed in INR Crores.
   RETAINED and TRADED records are excluded.
*/

SELECT
    t.team_name,

    COUNT(DISTINCT a.player_id) AS players_bought,

    ROUND(
        SUM(a.final_price) / 10000000,
        2
    ) AS total_spent_cr,

    ROUND(
        AVG(a.final_price) / 10000000,
        2
    ) AS average_purchase_price_cr,

    ROUND(
        MAX(a.final_price) / 10000000,
        2
    ) AS highest_purchase_cr

FROM auction_transactions a

JOIN teams t
    ON a.team_code = t.team_code

WHERE a.event_code = 'IPL_2027_AUCTION_DEC_2026'
  AND a.player_status = 'SOLD'
  AND a.currency = 'INR'
  AND a.final_price IS NOT NULL

GROUP BY t.team_name

ORDER BY total_spent_cr DESC;


/* =========================================================
   END OF SECTION 15
   ========================================================= */



/* =========================================================
   SECTION 16: IPL 2027 AUCTION — SPENDING BY PLAYER ROLE
   ========================================================= */


/* 16.1 Franchise spending by player role

   SOLD transactions only.
   Prices are displayed in INR Crores.
*/

SELECT
    t.team_name,
    a.player_role,

    COUNT(DISTINCT a.player_id) AS players_bought,

    ROUND(
        SUM(a.final_price) / 10000000,
        2
    ) AS total_spending_cr,

    ROUND(
        AVG(a.final_price) / 10000000,
        2
    ) AS average_price_cr,

    ROUND(
        MAX(a.final_price) / 10000000,
        2
    ) AS highest_purchase_cr

FROM auction_transactions a

JOIN teams t
    ON a.team_code = t.team_code

WHERE a.event_code = 'IPL_2027_AUCTION_DEC_2026'
  AND a.player_status = 'SOLD'
  AND a.currency = 'INR'
  AND a.final_price IS NOT NULL

GROUP BY
    t.team_name,
    a.player_role

ORDER BY
    t.team_name,
    total_spending_cr DESC;


/* =========================================================
   END OF SECTION 16
   ========================================================= */


/* =========================================================
   SECTION 17: IPL 2027 AUCTION — INDIAN VS OVERSEAS
   ========================================================= */


/* 17.1 Indian vs overseas player spending
   - SOLD players only.
   - Spending displayed in INR Crores.
   - Spending percentage remains unchanged.
*/

SELECT
    CASE
        WHEN n.standardized_nationality = 'India'
            THEN 'Indian'
        WHEN n.standardized_nationality IS NULL
            THEN 'Unknown'
        ELSE 'Overseas'
    END AS player_category,

    COUNT(DISTINCT a.player_id) AS players_bought,

    ROUND(
        SUM(a.final_price) / 10000000,
        2
    ) AS total_spending_cr,

    ROUND(
        AVG(a.final_price) / 10000000,
        2
    ) AS average_purchase_price_cr,

    ROUND(
        SUM(a.final_price) * 100.0 /
        SUM(SUM(a.final_price)) OVER (),
        2
    ) AS spending_percentage

FROM auction_transactions a

LEFT JOIN player_nationality_mapping n
    ON a.player_id = n.player_id

WHERE a.event_code = 'IPL_2027_AUCTION_DEC_2026'
  AND a.player_status = 'SOLD'
  AND a.currency = 'INR'
  AND a.final_price IS NOT NULL

GROUP BY player_category
ORDER BY total_spending_cr DESC;


/* =========================================================
   END OF SECTION 17
   ========================================================= */
/* =========================================================
   SECTION 18: IPL 2027 AUCTION — TOP 10 PURCHASES
   ========================================================= */


/* 18.1 Top 10 most expensive purchases
   - SOLD players only.
   - Base and purchase prices displayed in INR Crores.
*/

SELECT
    p.player_name,
    t.team_name,
    a.player_role,
    n.standardized_nationality AS nationality,

    ROUND(a.base_price / 10000000, 2) AS base_price_cr,

    ROUND(a.final_price / 10000000, 2) AS purchase_price_cr,

    a.auction_year,
    a.ipl_season

FROM auction_transactions a

JOIN players p
    ON a.player_id = p.player_id

JOIN teams t
    ON a.team_code = t.team_code

LEFT JOIN player_nationality_mapping n
    ON a.player_id = n.player_id

WHERE a.event_code = 'IPL_2027_AUCTION_DEC_2026'
  AND a.player_status = 'SOLD'
  AND a.currency = 'INR'
  AND a.final_price IS NOT NULL

ORDER BY a.final_price DESC
LIMIT 10;


/* =========================================================
   END OF SECTION 18
   ========================================================= */
/* =========================================================
   SECTION 19: IPL 2027 AUCTION — BIDDING PREMIUMS
   ========================================================= */


/* 19.1 Top 15 purchases by base-price multiple
   - Prices displayed in INR Crores.
   - Multiples and premium percentages remain unchanged.
*/

SELECT
    p.player_name,
    t.team_name,
    a.player_role,

    ROUND(a.base_price / 10000000, 2) AS base_price_cr,

    ROUND(a.final_price / 10000000, 2) AS final_price_cr,

    ROUND(
        a.final_price / NULLIF(a.base_price, 0),
        2
    ) AS price_multiple,

    ROUND(
        ((a.final_price - a.base_price) /
        NULLIF(a.base_price, 0)) * 100,
        2
    ) AS premium_percentage

FROM auction_transactions a

JOIN players p
    ON a.player_id = p.player_id

JOIN teams t
    ON a.team_code = t.team_code

WHERE a.event_code = 'IPL_2027_AUCTION_DEC_2026'
  AND a.player_status = 'SOLD'
  AND a.currency = 'INR'
  AND a.base_price > 0
  AND a.final_price IS NOT NULL

ORDER BY price_multiple DESC
LIMIT 15;


/* =========================================================
   END OF SECTION 19
   ========================================================= */
/* =========================================================
   SECTION 20: FINAL DATA QUALITY VALIDATION
   ========================================================= */


/* 20.1 Final database quality summary */

SELECT
    COUNT(*) AS total_transactions,

    COUNT(DISTINCT player_id) AS unique_players,

    COUNT(DISTINCT auction_year) AS auction_years,

    SUM(
        CASE
            WHEN verification_status = 'VERIFIED'
            THEN 1 ELSE 0
        END
    ) AS verified_records,

    SUM(
        CASE
            WHEN verification_status = 'PARTIALLY_VERIFIED'
            THEN 1 ELSE 0
        END
    ) AS partially_verified_records,

    SUM(
        CASE
            WHEN verification_status = 'UNVERIFIED'
            THEN 1 ELSE 0
        END
    ) AS unverified_records,

    SUM(
        CASE
            WHEN final_price IS NULL
            THEN 1 ELSE 0
        END
    ) AS missing_final_prices,

    SUM(
        CASE
            WHEN base_price IS NULL
            THEN 1 ELSE 0
        END
    ) AS missing_base_prices,

    SUM(
        CASE
            WHEN verification_status IS NULL
            THEN 1 ELSE 0
        END
    ) AS missing_verification_status,

    ROUND(
        SUM(
            CASE
                WHEN verification_status = 'VERIFIED'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS verification_coverage_percentage,

    SUM(
        CASE
            WHEN verification_status IN (
                'VERIFIED',
                'PARTIALLY_VERIFIED',
                'UNVERIFIED'
            )
            THEN 1 ELSE 0
        END
    ) AS classified_records

FROM auction_transactions;


/* =========================================================
   END OF SECTION 20
   ========================================================= */