import streamlit as st
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv
import os


st.set_page_config(
    page_title="Tennis Analytics Explorer",
    layout="wide"
)

# LOAD ENV 
load_dotenv()

engine = create_engine(
    f"mysql+mysqlconnector://{os.getenv('DB_USER')}:{os.getenv('DB_PASSWORD')}@localhost/{os.getenv('DB_NAME')}"
)

# TITLE
st.title("🎾 Tennis Analytics Explorer")
st.caption("Game Analytics – Unlocking Tennis Data")

# SIDEBAR FILTERS
st.sidebar.header("Filters")

categories = pd.read_sql("SELECT DISTINCT category_name FROM categories", engine)
category = st.sidebar.selectbox("Category", categories["category_name"])

types = pd.read_sql("SELECT DISTINCT type FROM competitions", engine)
comp_type = st.sidebar.selectbox("Competition Type", types["type"])

years = pd.read_sql("SELECT DISTINCT year FROM seasons ORDER BY year", engine)

search_text = st.sidebar.text_input("Search Competition")

# KPI DASHBOARD 
st.subheader("📊 Summary Statistics")

col1, col2, col3 = st.columns(3)

col1.metric(
    "Total Competitions",
    pd.read_sql("SELECT COUNT(*) cnt FROM competitions", engine).iloc[0, 0]
)

col2.metric(
    "Countries Represented",
    pd.read_sql("SELECT COUNT(DISTINCT country_name) cnt FROM venues", engine).iloc[0, 0]
)

col3.metric(
    "Max Seasons for Competition",
    pd.read_sql("""
        SELECT MAX(season_count) FROM (
            SELECT COUNT(*) season_count
            FROM seasons
            GROUP BY competition_id
        ) t
    """, engine).iloc[0, 0]
)

# SEARCH & FILTER COMPETITIONS
st.subheader("🔍 Competitions Explorer")

query = f"""
SELECT 
    c.competition_name,
    c.type,
    c.gender,
    cat.category_name
FROM competitions c
JOIN categories cat ON c.category_id = cat.category_id
WHERE cat.category_name = '{category}'
AND c.type = '{comp_type}'
"""


df = pd.read_sql(query, engine)

if search_text:
    df = df[df["competition_name"].str.contains(search_text, case=False)]

st.dataframe(df, use_container_width=True)

# COUNTRY-WISE ANALYSIS
st.subheader("🌍 Country-wise Venue Analysis")

country_df = pd.read_sql("""
SELECT 
    country_name,
    COUNT(*) total_venues
FROM venues
GROUP BY country_name
ORDER BY total_venues DESC
""", engine)

st.bar_chart(country_df.set_index("country_name"))

# SEASONS PER YEAR
st.subheader("📈 Seasons per Year")

df_season_year = pd.read_sql("""
SELECT year, COUNT(*) AS total_seasons
FROM seasons
GROUP BY year
ORDER BY year
""", engine)

st.line_chart(df_season_year.set_index("year"))

# LEADERBOARD (PROJECT-VALID)
st.subheader("🏆 Leaderboards")

col1, col2 = st.columns(2)

with col1:
    st.markdown("### Top Competitions by Seasons")
    top_seasons = pd.read_sql("""
        SELECT c.competition_name, COUNT(s.season_id) total_seasons
        FROM competitions c
        JOIN seasons s ON c.competition_id = s.competition_id
        GROUP BY c.competition_name
        ORDER BY total_seasons DESC
        LIMIT 10
    """, engine)
    st.table(top_seasons)

with col2:
    st.markdown("### Countries with Most Venues")
    st.table(country_df.head(10))

# FOOTER
st.markdown("---")
st.caption("Data Source: SportRadar Tennis API (Trial)")
