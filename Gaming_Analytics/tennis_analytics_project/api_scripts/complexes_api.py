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


url = f"https://api.sportradar.com/tennis/trial/v3/en/complexes.json?api_key={API_KEY}"
data = requests.get(url).json()

complexes = []
venues = []

for c in data['complexes']:
    complexes.append({
        "complex_id": c['id'],
        "complex_name": c['name']
    })

    for v in c.get('venues', []):
        venues.append({
            "venue_id": v['id'],
            "venue_name": v['name'],
            "city_name": v['city_name'],
            "country_name": v['country_name'],
            "country_code": v['country_code'],
            "timezone": v['timezone'],
            "complex_id": c['id']
        })

pd.DataFrame(complexes).to_sql("complexes", engine, if_exists="append", index=False)
pd.DataFrame(venues).to_sql("venues", engine, if_exists="append", index=False)

print("Complexes and venues inserted")
