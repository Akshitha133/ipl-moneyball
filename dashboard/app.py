
import streamlit as st
import pandas as pd
import plotly.express as px

from sqlalchemy import text
from db_connection import get_engine


# --------------------------------------------------
# PAGE CONFIGURATION
# --------------------------------------------------

st.set_page_config(
    page_title="IPL Moneyball | Auction Intelligence",
    page_icon="🏏",
    layout="wide"
)


# --------------------------------------------------
# DATABASE QUERY FUNCTION
# --------------------------------------------------

@st.cache_data(ttl=300)
def run_query(query, params=None):
    engine = get_engine()

    with engine.connect() as connection:
        return pd.read_sql_query(
            text(query),
            connection,
            params=params or {}
        )


# --------------------------------------------------
# HEADER
# --------------------------------------------------
st.title("IPL MONEYBALL")

st.subheader(
    "Auction Intelligence & Franchise Performance"
)

st.markdown(
    """
    Explore 19 seasons of IPL auction data through
    franchise spending, player valuations and auction trends.
    """
)

st.caption("HISTORICAL IPL AUCTION ANALYSIS  |  2008–2026")

st.divider()


# --------------------------------------------------
# SIDEBAR FILTERS
# --------------------------------------------------

st.sidebar.title("Dashboard Filters")

year_range = st.sidebar.slider(
    "Auction Year",
    min_value=2008,
    max_value=2026,
    value=(2008, 2026),
    step=1
)

params = {
    "year_start": year_range[0],
    "year_end": year_range[1]
}

st.sidebar.caption(
    f"Showing auction years {year_range[0]}–{year_range[1]}"
)


# --------------------------------------------------
# TABS
# --------------------------------------------------

overview, franchise, players, insights = st.tabs([
    "Overview",
    "Franchise Analysis",
    "Player Analysis",
    "Auction Insights"
])


# ==================================================
# TAB 1: OVERVIEW
# ==================================================

with overview:

    st.header("Auction Overview")

    kpi_query = """
        SELECT
            COUNT(*) AS total_transactions,
            COUNT(DISTINCT player_id) AS unique_players,
            COUNT(DISTINCT auction_year) AS auction_years,

            ROUND(
                100.0 * SUM(
                    CASE
                        WHEN verification_status = 'VERIFIED'
                        THEN 1 ELSE 0
                    END
                ) / COUNT(*),
                2
            ) AS verification_percentage

        FROM auction_transactions

        WHERE auction_year BETWEEN :year_start AND :year_end
    """

    kpi = run_query(kpi_query, params).iloc[0]

    col1, col2, col3, col4 = st.columns(4)

    with col1:
        with st.container(border=True):
            st.metric(
                "Transactions",
                f"{int(kpi['total_transactions']):,}"
            )

    with col2:
        with st.container(border=True):
            st.metric(
                "Unique Players",
                f"{int(kpi['unique_players']):,}"
            )

    with col3:
        with st.container(border=True):
            st.metric(
                "Auction Years",
                int(kpi["auction_years"])
            )

    with col4:
        with st.container(border=True):
            st.metric(
                "Verified Records",
                f"{kpi['verification_percentage']:.2f}%"
            )

    st.divider()

    st.subheader("Fresh Auction Spending")

    spending_query = """
        SELECT
            currency,
            SUM(final_price) AS total_spending

        FROM auction_transactions

        WHERE player_status = 'SOLD'
          AND final_price IS NOT NULL
          AND (
    (currency = 'INR' AND auction_year BETWEEN 2008 AND 2027)
    OR
    (currency = 'USD' AND auction_year BETWEEN 2013 AND 2027)
)

        GROUP BY currency
    """

    spending = run_query(spending_query, params)

    inr_total = spending.loc[
        spending["currency"] == "INR",
        "total_spending"
    ].sum()

    usd_total = spending.loc[
        spending["currency"] == "USD",
        "total_spending"
    ].sum()

    col1, col2 = st.columns(2)

    with col1:
        with st.container(border=True):
            st.metric(
                "INR Auction Spending",
                f"₹{inr_total / 10_000_000:,.2f} Cr"
            )

    with col2:
        with st.container(border=True):
            st.metric(
                "USD Auction Spending",
                f"${usd_total / 1_000_000:,.2f} Million"
            )

    st.divider()

    st.subheader("Annual Auction Spending Trend")

    trend_query = """
        SELECT
            auction_year,
            currency,
            SUM(final_price) AS total_spending

        FROM auction_transactions

        WHERE player_status = 'SOLD'
          AND final_price IS NOT NULL

        GROUP BY auction_year, currency
        ORDER BY auction_year
    """

    
    trend = run_query(trend_query, params)

    if not trend.empty:

        trend["display_spending"] = trend.apply(
            lambda row:
                float(row["total_spending"]) / 10_000_000
                if row["currency"] == "INR"
                else float(row["total_spending"]) / 1_000_000,
            axis=1
        )

        col1, col2 = st.columns(2)

        with col1:

            inr_trend = trend[
                trend["currency"] == "INR"
            ]

            fig = px.line(
                inr_trend,
                x="auction_year",
                y="display_spending",
                markers=True,
                title="INR Spending by Auction Year",
                labels={
                    "auction_year": "Auction Year",
                    "display_spending": "Spending (₹ Crores)"
                }
            )

            fig.update_traces(
                line=dict(width=3),
                marker=dict(size=8),
                mode="lines+markers",
                hovertemplate=(
                    "Auction Year: %{x}"
                    "<br>Spending: ₹%{y:,.2f} Crores"
                    "<extra></extra>"
                )
            )

            fig.update_layout(
                height=380,
                hovermode="x unified",
                xaxis=dict(
                    title="Auction Year",
                    dtick=1,
                    showgrid=False
                ),
                yaxis=dict(
                    title="Spending (₹ Crores)",
                    tickformat=",.2f",
                    rangemode="tozero"
                ),
                margin=dict(l=20, r=20, t=60, b=20)
            )

            st.plotly_chart(fig, use_container_width=True)

        with col2:

            usd_trend = trend[
                trend["currency"] == "USD"
            ]

            fig = px.line(
                usd_trend,
                x="auction_year",
                y="display_spending",
                markers=True,
                title="USD Spending by Auction Year",
                labels={
                    "auction_year": "Auction Year",
                    "display_spending": "Spending (USD Millions)"
                }
            )

            fig.update_traces(
                line=dict(width=3),
                marker=dict(size=8),
                mode="lines+markers",
                hovertemplate=(
                    "Auction Year: %{x}"
                    "<br>Spending: $%{y:,.2f} Million"
                    "<extra></extra>"
                )
            )

            fig.update_layout(
                height=380,
                hovermode="x unified",
                xaxis=dict(
                    title="Auction Year",
                    dtick=1,
                    showgrid=False
                ),
                yaxis=dict(
                    title="Spending (USD Millions)",
                    tickformat=",.2f",
                    rangemode="tozero"
                ),
                margin=dict(l=20, r=20, t=60, b=20)
            )

            st.plotly_chart(fig, use_container_width=True)

    else:
        st.info("No spending data available.")

# ==================================================
# TAB 2: FRANCHISE ANALYSIS
# ==================================================

with franchise:

    st.header("Franchise Performance Analysis")

    currency_choice = st.selectbox(
        "Select Currency",
        ["INR", "USD"],
        key="franchise_currency"
    )

    franchise_query = """
        SELECT
            COALESCE(t.team_name, a.team_code, 'Unknown') AS franchise_name,
            a.currency,
            COUNT(*) AS total_purchases,
            COUNT(DISTINCT a.player_id) AS unique_players,
            SUM(a.final_price) AS total_spending

        FROM auction_transactions a

        LEFT JOIN teams t
            ON a.team_code = t.team_code

        WHERE a.player_status = 'SOLD'
          AND a.final_price IS NOT NULL
          AND a.currency = :currency
          AND a.auction_year BETWEEN :year_start AND :year_end

        GROUP BY
            COALESCE(t.team_name, a.team_code, 'Unknown'),
            a.currency

        ORDER BY total_spending DESC
    """

    franchise_params = {
        **params,
        "currency": currency_choice
    }

    franchise_data = run_query(
        franchise_query,
        franchise_params
    )

    if not franchise_data.empty:

        if currency_choice == "INR":
            franchise_data["display_spending"] = (
                franchise_data["total_spending"].astype(float)
                / 10_000_000
            )
            spending_label = "Auction Spending (₹ Crores)"

        else:
            franchise_data["display_spending"] = (
                franchise_data["total_spending"].astype(float)
                / 1_000_000
            )
            spending_label = "Auction Spending (USD Millions)"

        st.subheader("Franchise Auction Spending")

        fig = px.bar(
            franchise_data.sort_values("display_spending"),
            x="display_spending",
            y="franchise_name",
            orientation="h",
            text="display_spending",
            title="Total Auction Spending by Franchise",
            labels={
                "display_spending": spending_label,
                "franchise_name": "Franchise"
            }
        )

        fig.update_layout(
            height=550,
            yaxis_title="Franchise",
            xaxis_title=spending_label,
            showlegend=False
        )

        st.plotly_chart(fig, use_container_width=True)

        st.divider()

        st.subheader("Franchise Spending Summary")

        display_data = franchise_data.copy()

        if currency_choice == "INR":
            display_data["total_spending"] = (
                display_data["display_spending"]
                .map(lambda x: f"₹{x:,.2f} Cr")
            )
        else:
            display_data["total_spending"] = (
                display_data["display_spending"]
                .map(lambda x: f"${x:,.2f} Million")
            )

        display_data = display_data.rename(columns={
            "franchise_name": "Franchise",
            "total_purchases": "Players Purchased",
            "unique_players": "Unique Players",
            "total_spending": "Total Spending"
        })

        st.dataframe(
            display_data[
                [
                    "Franchise",
                    "Players Purchased",
                    "Unique Players",
                    "Total Spending"
                ]
            ],
            use_container_width=True,
            hide_index=True
        )

    else:
        st.info("No franchise auction data available for the selected filters.")


# ==================================================
# TAB 3: PLAYER ANALYSIS
# ==================================================

with players:

    st.header("Player Auction Analysis")

    currency_choice = st.selectbox(
        "Select Currency",
        ["INR", "USD"]
    )

    player_query = """
        SELECT
            p.player_name,
            a.auction_year,
            a.ipl_season,
            a.player_role,
            t.team_name,
            a.final_price,
            a.currency

        FROM auction_transactions a

        JOIN players p
            ON a.player_id = p.player_id

        LEFT JOIN teams t
            ON a.team_code = t.team_code

        WHERE a.player_status = 'SOLD'
          AND a.final_price IS NOT NULL
          AND a.currency = :currency
          AND a.auction_year BETWEEN :year_start AND :year_end

        ORDER BY a.final_price DESC

        LIMIT 20
    """

    player_params = {
        **params,
        "currency": currency_choice
    }

    player_data = run_query(
        player_query,
        player_params
    )

    if not player_data.empty:

        st.subheader("Top 20 Auction Purchases")

        if currency_choice == "INR":

            player_data["final_price_display"] = (
                player_data["final_price"].astype(float)
                / 10_000_000
            ).map(lambda x: f"₹{x:,.2f} Cr")

        else:

            player_data["final_price_display"] = (
                player_data["final_price"].astype(float)
                / 1_000_000
            ).map(lambda x: f"${x:,.2f} Million")

        st.dataframe(
            player_data.drop(columns=["final_price"]),
            use_container_width=True,
            hide_index=True
        )

        chart_data = player_data.copy()

        if currency_choice == "INR":
            chart_data["display_price"] = (
                chart_data["final_price"].astype(float)
                / 10_000_000
            )
            price_label = "Price (₹ Crores)"
        else:
            chart_data["display_price"] = (
                chart_data["final_price"].astype(float)
                / 1_000_000
            )
            price_label = "Price (USD Millions)"
        franchise_colors = {
            "Chennai Super Kings": "#D6A300",
            "Mumbai Indians": "#004BA0",
            "Royal Challengers Bengaluru": "#D71920",
            "Kolkata Knight Riders": "#7B2D8E",
            "Sunrisers Hyderabad": "#F26522",
            "Rajasthan Royals": "#E91E8C",
            "Delhi Capitals": "#2564AE",
            "Punjab Kings": "#ED1B24",
            "Gujarat Lions": "#FFD700",
            "Gujarat Titans": "#1B3A4B",
            "Lucknow Super Giants": "#00AEEF",
            "Deccan Chargers": "#8B0000",
            "Kochi Tuskers Kerala": "#F28C28",
            "Pune Warriors India": "#315B9A",
            "Rising Pune Supergiant": "#6B1F36"
        }

        fig = px.bar(
            chart_data.sort_values("display_price"),
            x="display_price",
            y="player_name",
            orientation="h",
            color="team_name",
            color_discrete_map=franchise_colors,
            title="Highest Auction Purchases by Franchise",
            labels={
                "display_price": price_label,
                "player_name": "Player",
                "team_name": "Franchise"
            }
        )

        fig.update_layout(
            legend_title_text="Franchise",
            yaxis_title="Player",
            xaxis_title=price_label
        )

        st.plotly_chart(fig, use_container_width=True)


# ==================================================
# TAB 4: AUCTION INSIGHTS
# ==================================================

with insights:

    st.header("Auction Intelligence")

    st.subheader("Repeatedly Unsold Players")

    unsold_query = """
        SELECT
            p.player_name,
            COUNT(DISTINCT a.auction_year) AS unsold_auction_years

        FROM auction_transactions a

        JOIN players p
            ON a.player_id = p.player_id

        WHERE a.player_status = 'UNSOLD'
          AND a.auction_year BETWEEN :year_start AND :year_end

        GROUP BY a.player_id, p.player_name

        HAVING COUNT(DISTINCT a.auction_year) >= 3

        ORDER BY unsold_auction_years DESC, p.player_name

        LIMIT 50
    """

    unsold_data = run_query(
        unsold_query,
        params
    )

    st.caption(
        "Players with UNSOLD records in at least three distinct "
        "auction years within the selected period."
    )

    st.dataframe(
        unsold_data,
        use_container_width=True,
        hide_index=True
    )

    st.divider()

    st.subheader("IPL 2027 Auction Results")

    auction_2027_query = """
        SELECT
            player_status,
            COUNT(*) AS total_records,
            SUM(
                CASE
                    WHEN player_status = 'SOLD'
                    THEN final_price
                    ELSE 0
                END
            ) AS sold_spending

        FROM auction_transactions

        WHERE event_code = 'IPL_2027_AUCTION_DEC_2026'

        GROUP BY player_status
        ORDER BY total_records DESC
    """

    auction_2027 = run_query(auction_2027_query)

    if not auction_2027.empty:

        st.dataframe(
            auction_2027,
            use_container_width=True,
            hide_index=True
        )

    else:
        st.info("2027 auction event was not found.")

    st.divider()

    st.subheader("Data Verification Quality")

    verification_query = """
        SELECT
            verification_status,
            COUNT(*) AS total_records

        FROM auction_transactions

        WHERE auction_year BETWEEN :year_start AND :year_end

        GROUP BY verification_status
        ORDER BY total_records DESC
    """

    verification_data = run_query(
        verification_query,
        params
    )

    fig = px.pie(
        verification_data,
        names="verification_status",
        values="total_records",
        title="Record Verification Distribution",
        hole=0.45
    )

    st.plotly_chart(fig, use_container_width=True)

    st.dataframe(
        verification_data,
        use_container_width=True,
        hide_index=True
    )


# --------------------------------------------------
# FOOTER
# --------------------------------------------------

st.divider()

st.caption(
    "IPL Moneyball | Auction Intelligence & Franchise "
    "Performance Analysis | MySQL + Python + Streamlit"
)

