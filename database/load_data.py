import osmnx as ox
import geopandas as gpd
import pandas as pd
import numpy as np
from sqlalchemy import create_engine, text
from shapely.geometry import Polygon, MultiPolygon
from faker import Faker
import random

# --- GENELLEŞTİRİLEBİLİR PARAMETRELER ---
PLACE_NAME = "Çankaya, Ankara, Turkey"
TARGET_SRID = 32636  # WGS 84 / UTM Zone 36N
MIN_ROWS_PER_TABLE = 200

# --- VERİTABANI BAĞLANTISI ---
DB_USER = "postgres"
DB_PASS = "12345"
DB_HOST = "localhost"
DB_PORT = "5432"
DB_NAME = "gmt352_eaa_gis"

engine = create_engine(f"postgresql+psycopg2://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}")
fake = Faker("tr_TR")
random.seed(42)
np.random.seed(42)

print(f"1) '{PLACE_NAME}' icin gercek OpenStreetMap verileri cekiliyor...")

# --- 1. GERÇEK YOL AĞI (ROAD_SEGMENT) ---
G = ox.graph_from_place(PLACE_NAME, network_type="walk", simplify=True)
gdf_roads = ox.graph_to_gdfs(G, nodes=False, edges=True).reset_index()
gdf_roads = gdf_roads.to_crs(epsg=TARGET_SRID)

gdf_roads = gdf_roads[gdf_roads.geometry.type == "LineString"].head(400).copy()
roads_df = gpd.GeoDataFrame({
    "road_name": gdf_roads["name"].apply(lambda x: str(x[0]) if isinstance(x, list) else (str(x) if pd.notna(x) else "Unnamed Street")),
    "road_type": gdf_roads["highway"].apply(lambda x: str(x[0]) if isinstance(x, list) else str(x)),
    "length_m": gdf_roads.geometry.length.round(2),
    "is_accessible": np.random.choice([True, False], size=len(gdf_roads), p=[0.85, 0.15]),
    "geom": gdf_roads.geometry
}, geometry="geom", crs=f"EPSG:{TARGET_SRID}")

roads_df.to_postgis("road_segment", engine, if_exists="append", index=False)
print(f"-> road_segment tablosuna {len(roads_df)} gercek OSM yol kaydi yuklendi.")

# --- 2. GERÇEK BİNALAR (BUILDING) ---
tags_bld = {"building": True}
gdf_bld = ox.features_from_place(PLACE_NAME, tags=tags_bld).to_crs(epsg=TARGET_SRID)
gdf_bld = gdf_bld[gdf_bld.geometry.type == "Polygon"].head(500).copy()

bld_floors = np.random.randint(2, 12, size=len(gdf_bld))
bld_df = gpd.GeoDataFrame({
    "building_type": gdf_bld["building"].fillna("residential").astype(str).str[:50],
    "floor_count": bld_floors,
    "estimated_residents": bld_floors * np.random.randint(4, 10, size=len(gdf_bld)),
    "geom": gdf_bld.geometry
}, geometry="geom", crs=f"EPSG:{TARGET_SRID}")

bld_df.to_postgis("building", engine, if_exists="append", index=False)
print(f"-> building tablosuna {len(bld_df)} gercek OSM bina kaydi yuklendi.")

# --- 3. GERÇEK PARK & TOPLANMA ALANLARI (ASSEMBLY_AREA) ---
tags_eaa = {"leisure": ["park", "playground", "pitch"]}
gdf_eaa = ox.features_from_place(PLACE_NAME, tags=tags_eaa).to_crs(epsg=TARGET_SRID)
gdf_eaa = gdf_eaa[gdf_eaa.geometry.type == "Polygon"].head(250).copy()

net_areas = gdf_eaa.geometry.area.round(2)
max_caps = (net_areas / 1.5).astype(int)
statuses = np.random.choice(["Active", "Full", "Damaged_Closed", "Planned"], size=len(gdf_eaa), p=[0.65, 0.20, 0.10, 0.05])
curr_occ = [int(c * random.uniform(0.2, 0.9)) if s == "Active" else (c if s == "Full" else 0) for c, s in zip(max_caps, statuses)]

eaa_df = gpd.GeoDataFrame({
    "name": gdf_eaa["name"].fillna("Emergency Assembly Area").astype(str).str[:145],
    "net_area_sqm": net_areas,
    "max_capacity": max_caps,
    "current_occupancy": curr_occ,
    "status": statuses,
    "has_water": np.random.choice([True, False], size=len(gdf_eaa), p=[0.75, 0.25]),
    "has_electricity": np.random.choice([True, False], size=len(gdf_eaa), p=[0.80, 0.20]),
    "disability_access": np.random.choice([True, False], size=len(gdf_eaa), p=[0.70, 0.30]),
    "geom": gdf_eaa.geometry
}, geometry="geom", crs=f"EPSG:{TARGET_SRID}")

eaa_df.to_postgis("assembly_area", engine, if_exists="append", index=False)
print(f"-> assembly_area tablosuna {len(eaa_df)} gercek OSM alan kaydi yuklendi.")

# --- 4. NEIGHBORHOOD (MAHALLELER - EN AZ 200 KAYIT İÇİN) ---
nb_rows = []
try:
    tags_nb = {"boundary": "administrative", "admin_level": ["9", "10"]}
    gdf_nb = ox.features_from_place(PLACE_NAME, tags=tags_nb).to_crs(epsg=TARGET_SRID)
    gdf_nb = gdf_nb[gdf_nb.geometry.type.isin(["Polygon", "MultiPolygon"])].copy()
    for idx, row in gdf_nb.iterrows():
        geom = MultiPolygon([row.geometry]) if row.geometry.type == "Polygon" else row.geometry
        nb_rows.append({
            "name": str(row.get("name", f"District Zone {idx}"))[:95],
            "total_population": random.randint(2000, 35000),
            "area_sqm": round(geom.area, 2),
            "geom": geom
        })
except Exception:
    pass

base_geom = gdf_eaa.geometry.union_all().convex_hull
minx, miny, maxx, maxy = base_geom.bounds
while len(nb_rows) < MIN_ROWS_PER_TABLE:
    x = random.uniform(minx, maxx - 500)
    y = random.uniform(miny, maxy - 500)
    poly = MultiPolygon([Polygon([(x, y), (x + 400, y), (x + 400, y + 400), (x, y + 400)])])
    nb_rows.append({
        "name": f"Sub-Zone {len(nb_rows) + 1}",
        "total_population": random.randint(1500, 15000),
        "area_sqm": round(poly.area, 2),
        "geom": poly
    })

nb_df = gpd.GeoDataFrame(nb_rows, geometry="geom", crs=f"EPSG:{TARGET_SRID}")
nb_df.to_postgis("neighborhood", engine, if_exists="append", index=False)
print(f"-> neighborhood tablosuna {len(nb_df)} kayit yuklendi.")

# --- 5. RESPONSE_TEAM (200+ SENTETİK SAHA EKİBİ) ---
agencies = ["AFAD Ankara", "Cankaya Municipality", "AKUT", "Kizilay", "UMKE"]
teams_data = [
    {
        "team_code": f"TM-{1000 + i}",
        "agency_name": random.choice(agencies),
        "leader_name": fake.name(),
        "contact_phone": fake.phone_number()[:25],
        "assigned_zone": f"Sector-{random.randint(1, 20)}"
    }
    for i in range(210)
]

pd.DataFrame(teams_data).to_sql("response_team", engine, if_exists="append", index=False)
print("-> response_team tablosuna 210 kayit yuklendi.")

# --- 6. INSPECTION_LOG (250+ SENTETİK DENETİM KAYDI) ---
with engine.connect() as conn:
    eaa_ids = [r[0] for r in conn.execute(text("SELECT eaa_id FROM assembly_area")).fetchall()]
    team_ids = [r[0] for r in conn.execute(text("SELECT team_id FROM response_team")).fetchall()]

logs_data = [
    {
        "eaa_id": random.choice(eaa_ids),
        "team_id": random.choice(team_ids),
        "reported_status": random.choice(["Active", "Full", "Damaged_Closed"]),
        "damage_level": random.choice(["None", "Low", "Moderate", "Severe"]),
        "notes": fake.sentence(nb_words=6)
    }
    for _ in range(250)
]

pd.DataFrame(logs_data).to_sql("inspection_log", engine, if_exists="append", index=False)
print("-> inspection_log tablosuna 250 kayit yuklendi.")
print("\nTUM VERILER BASARIYLA YUKLENDI!")