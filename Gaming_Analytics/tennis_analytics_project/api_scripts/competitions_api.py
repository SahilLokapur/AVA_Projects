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

url = f"https://api.sportradar.com/tennis/trial/v3/en/competitions.json?api_key={API_KEY}"
response = requests.get(url)
data = response.json()

categories = []
competitions = []

for comp in data['competitions']:
    cat = comp['category']
    categories.append({
        "category_id": cat['id'],
        "category_name": cat['name']
    })

    competitions.append({
        "competition_id": comp['id'],
        "competition_name": comp['name'],
        "parent_id": comp.get('parent_id'),
        "type": comp.get('type'),
        "gender": comp.get('gender'),
        "category_id": cat['id']
    })

pd.DataFrame(categories).drop_duplicates().to_sql(
    "categories", engine, if_exists="append", index=False
)

pd.DataFrame(competitions).to_sql(
    "competitions", engine, if_exists="append", index=False
)

print("Competitions data inserted successfully")
