import requests
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv
import os

load_dotenv()

API_KEY = os.getenv("SPORTRADAR_API_KEY")
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_NAME = os.getenv("DB_NAME")

engine = create_engine(
    f"mysql+mysqlconnector://{DB_USER}:{DB_PASSWORD}@localhost/{DB_NAME}"
)

url = f"https://api.sportradar.com/tennis/trial/v3/en/rankings/doubles.json?api_key={API_KEY}"
response = requests.get(url)
data = response.json()

# ✅ SAFETY CHECK
if "rankings" in data:
    ranking_list = data["rankings"][0].get("competitor_rankings", [])
elif "competitor_rankings" in data:
    ranking_list = data["competitor_rankings"]
else:
    print("Rankings data not available with current API key.")
    exit()

competitors = []
rankings = []

for item in ranking_list:
    comp = item.get("competitor", {})

    competitors.append({
        "competitor_id": comp.get("id"),
        "name": comp.get("name"),
        "country": comp.get("country"),
        "country_code": comp.get("country_code"),
        "abbreviation": comp.get("abbreviation")
    })

    rankings.append({
        "rank": item.get("rank"),
        "movement": item.get("movement"),
        "points": item.get("points"),
        "competitions_played": item.get("competitions_played"),
        "competitor_id": comp.get("id")
    })

if competitors and rankings:
    pd.DataFrame(competitors).drop_duplicates().to_sql(
        "competitors", engine, if_exists="append", index=False
    )
    pd.DataFrame(rankings).to_sql(
        "competitor_rankings", engine, if_exists="append", index=False
    )
    print("Rankings data inserted successfully")
else:
    print("No rankings inserted (API limitation)")
