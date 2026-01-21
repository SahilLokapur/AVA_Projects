import requests
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv
import os

# Load environment variables
load_dotenv()

API_KEY = os.getenv("SPORTRADAR_API_KEY")
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_NAME = os.getenv("DB_NAME")

# Database connection
engine = create_engine(
    f"mysql+mysqlconnector://{DB_USER}:{DB_PASSWORD}@localhost/{DB_NAME}"
)

# Seasons API endpoint
url = f"https://api.sportradar.com/tennis/trial/v3/en/seasons.json?api_key={API_KEY}"

response = requests.get(url)
data = response.json()

# Safety check
if "seasons" not in data:
    print("Seasons data not available with current API key.")
    exit()

seasons_list = []

for season in data["seasons"]:
    seasons_list.append({
        "season_id": season.get("id"),
        "season_name": season.get("name"),
        "year": season.get("year"),
        "competition_id": season.get("competition_id")
    })

df_seasons = pd.DataFrame(seasons_list)

if not df_seasons.empty:
    df_seasons.to_sql(
        "seasons",
        engine,
        if_exists="append",
        index=False
    )
    print("Seasons data inserted successfully")
else:
    print("No seasons data found")
