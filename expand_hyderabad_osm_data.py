#!/usr/bin/env python3
"""
Expand Hyderabad tourism coverage using OpenStreetMap Overpass API.

What it does:
- Pulls places from OSM across Hyderabad boundary
- Maps OSM types to BharatNavX categories
- Upserts areas and tourist places in MySQL
- Adds Google Maps link, coordinates, and sensible defaults
"""

import os
import time
from typing import Dict, List, Optional, Tuple

import mysql.connector
import requests
from dotenv import load_dotenv
from urllib.parse import quote_plus

load_dotenv()

DB_HOST = "localhost"
DB_USER = "root"
DB_PASS = os.getenv("DB_PASSWORD")
DB_NAME = "hyderabad_tourism"

OVERPASS_URL = "https://overpass-api.de/api/interpreter"
OVERPASS_ENDPOINTS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass.nchc.org.tw/api/interpreter",
]
REQUEST_TIMEOUT = 120

# Keep mapping aligned with DB enum values in schema.sql
CATEGORY_MAP = {
    "tourism:attraction": "Heritage",
    "tourism:museum": "Museum",
    "tourism:viewpoint": "Nature & Parks",
    "tourism:theme_park": "Entertainment",
    "tourism:zoo": "Nature & Parks",
    "amenity:place_of_worship": "Religious",
    "amenity:restaurant": "Food & Dining",
    "amenity:cafe": "Food & Dining",
    "leisure:park": "Nature & Parks",
    "leisure:garden": "Nature & Parks",
    "leisure:nature_reserve": "Nature & Parks",
    "shop:mall": "Shopping",
    "shop:marketplace": "Shopping",
    "natural:water": "Lakes & Waterfront",
}

TIME_REQUIRED_BY_CATEGORY = {
    "Heritage": 2.0,
    "Religious": 1.0,
    "Museum": 2.0,
    "Food & Dining": 1.2,
    "Nature & Parks": 1.8,
    "Shopping": 1.5,
    "Entertainment": 2.5,
    "Lakes & Waterfront": 1.5,
}


def connect_db():
    return mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        charset="utf8mb4",
    )


def overpass_query() -> str:
    # Hyderabad boundary + curated tags for tourism/search use-cases.
    return """
[out:json][timeout:120];
area["name"="Hyderabad"]["boundary"="administrative"]->.h;
(
  nwr["tourism"~"attraction|museum|viewpoint|theme_park|zoo"](area.h);
  nwr["amenity"~"place_of_worship|restaurant|cafe"](area.h);
  nwr["leisure"~"park|garden|nature_reserve"](area.h);
  nwr["shop"~"mall|marketplace"](area.h);
  nwr["natural"="water"](area.h);
);
out center tags;
""".strip()


def fetch_osm_elements() -> List[Dict]:
    last_error = None
    for endpoint in OVERPASS_ENDPOINTS:
        try:
            resp = requests.post(
                endpoint,
                data={"data": overpass_query()},
                timeout=REQUEST_TIMEOUT,
            )
            resp.raise_for_status()
            payload = resp.json()
            elements = payload.get("elements", [])
            if elements:
                return elements
        except Exception as exc:
            last_error = exc
            continue

    raise RuntimeError(f"All Overpass endpoints failed: {last_error}")


def detect_category(tags: Dict[str, str]) -> Optional[str]:
    candidates = [
        ("tourism", tags.get("tourism")),
        ("amenity", tags.get("amenity")),
        ("leisure", tags.get("leisure")),
        ("shop", tags.get("shop")),
        ("natural", tags.get("natural")),
    ]
    for k, v in candidates:
        if v:
            mapped = CATEGORY_MAP.get(f"{k}:{v}")
            if mapped:
                return mapped
    return None


def normalize_name(name: str) -> str:
    return (name or "").strip()


def extract_lat_lon(el: Dict) -> Tuple[Optional[float], Optional[float]]:
    if "lat" in el and "lon" in el:
        return el.get("lat"), el.get("lon")
    center = el.get("center") or {}
    return center.get("lat"), center.get("lon")


def infer_area(tags: Dict[str, str]) -> str:
    for key in ["addr:suburb", "addr:neighbourhood", "addr:city_district", "is_in:suburb"]:
        val = tags.get(key)
        if val:
            return val.strip()[:100]
    return "Hyderabad City"


def infer_zone(tags: Dict[str, str]) -> str:
    district = tags.get("addr:city_district", "").lower()
    if any(x in district for x in ["south", "old"]):
        return "South"
    if any(x in district for x in ["north", "secunderabad"]):
        return "North"
    if any(x in district for x in ["east"]):
        return "East"
    if any(x in district for x in ["west", "hitech", "gachibowli"]):
        return "West"
    return "Central"


def build_maps_url(name: str, address: str, area_name: str) -> str:
    query = " ".join([p for p in [name, address, area_name, "Hyderabad"] if p])
    return f"https://www.google.com/maps/search/?api=1&query={quote_plus(query)}"


def ensure_area(cursor, area_name: str, zone: str) -> int:
    cursor.execute("SELECT id FROM areas WHERE area_name=%s", (area_name,))
    row = cursor.fetchone()
    if row:
        return row[0]

    cursor.execute(
        "INSERT INTO areas (area_name, zone, description) VALUES (%s, %s, %s)",
        (area_name, zone, f"Auto-imported area from OSM ({zone} zone)"),
    )
    return cursor.lastrowid


def upsert_place(cursor, place: Dict):
    # name is UNIQUE in table, so ON DUPLICATE KEY UPDATE works on name.
    sql = """
    INSERT INTO tourist_places (
        name, category, rating, area_id, time_required, description, highlights,
        entry_fee_indian, entry_fee_foreign, best_time, timings, address,
        latitude, longitude, google_maps_url, tips, nearest_metro, is_must_see, is_free
    ) VALUES (
        %(name)s, %(category)s, %(rating)s, %(area_id)s, %(time_required)s, %(description)s, %(highlights)s,
        %(entry_fee_indian)s, %(entry_fee_foreign)s, %(best_time)s, %(timings)s, %(address)s,
        %(latitude)s, %(longitude)s, %(google_maps_url)s, %(tips)s, %(nearest_metro)s, %(is_must_see)s, %(is_free)s
    )
    ON DUPLICATE KEY UPDATE
        category = VALUES(category),
        rating = GREATEST(rating, VALUES(rating)),
        area_id = VALUES(area_id),
        time_required = VALUES(time_required),
        description = VALUES(description),
        highlights = VALUES(highlights),
        timings = VALUES(timings),
        address = VALUES(address),
        latitude = VALUES(latitude),
        longitude = VALUES(longitude),
        google_maps_url = VALUES(google_maps_url)
    """
    cursor.execute(sql, place)


def build_place_record(el: Dict, area_id: int, area_name: str, category: str) -> Dict:
    tags = el.get("tags", {})
    name = normalize_name(tags.get("name", ""))
    lat, lon = extract_lat_lon(el)

    address = ", ".join(
        [
            x for x in [
                tags.get("addr:housenumber"),
                tags.get("addr:street"),
                tags.get("addr:suburb") or area_name,
                tags.get("addr:city") or "Hyderabad",
            ]
            if x
        ]
    )
    if not address:
        address = f"{area_name}, Hyderabad"

    desc = tags.get("description") or f"Auto-imported {category.lower()} destination in Hyderabad from OpenStreetMap."
    highlights = ", ".join([
        x for x in [
            tags.get("tourism"),
            tags.get("amenity"),
            tags.get("leisure"),
            tags.get("shop"),
        ]
        if x
    ])

    return {
        "name": name,
        "category": category,
        "rating": 4.0,
        "area_id": area_id,
        "time_required": TIME_REQUIRED_BY_CATEGORY.get(category, 1.5),
        "description": desc[:4000],
        "highlights": highlights[:1000] if highlights else None,
        "entry_fee_indian": 0.0,
        "entry_fee_foreign": 0.0,
        "best_time": "Year-round",
        "timings": tags.get("opening_hours", "Check locally"),
        "address": address[:300],
        "latitude": lat,
        "longitude": lon,
        "google_maps_url": build_maps_url(name, address, area_name),
        "tips": "Auto-imported listing. Verify details before visit.",
        "nearest_metro": tags.get("railway", "Not specified")[:100],
        "is_must_see": 0,
        "is_free": 1,
    }


FALLBACK_PLACES = [
    {
        "name": "Telangana Secretariat",
        "category": "Heritage",
        "area_name": "Hyderabad City",
        "zone": "Central",
        "description": "Modern administrative landmark and a strong visual anchor for the city centre.",
        "address": "Secretariat Road, Hyderabad",
    },
    {
        "name": "Paigah Tombs",
        "category": "Heritage",
        "area_name": "Old City",
        "zone": "South",
        "description": "Ornate marble mausoleums of the Paigah nobles with distinctive lattice architecture.",
        "address": "Santosh Nagar, Hyderabad",
    },
    {
        "name": "KBR National Park",
        "category": "Nature & Parks",
        "area_name": "Jubilee Hills",
        "zone": "West",
        "description": "Large urban forest ideal for walking, birding and calm morning exercise.",
        "address": "Jubilee Hills, Hyderabad",
    },
    {
        "name": "Durgam Cheruvu Cable Bridge",
        "category": "Nature & Parks",
        "area_name": "Madhapur",
        "zone": "West",
        "description": "Illuminated pedestrian bridge with lake and skyline views.",
        "address": "Madhapur, Hyderabad",
    },
    {
        "name": "Prasads IMAX",
        "category": "Entertainment",
        "area_name": "Somajiguda",
        "zone": "Central",
        "description": "Large-format cinema and entertainment stop on the Hussain Sagar edge.",
        "address": "NTR Marg, Hyderabad",
    },
    {
        "name": "Shilparamam",
        "category": "Entertainment",
        "area_name": "Madhapur",
        "zone": "West",
        "description": "Craft village with artisan stalls and cultural shows near the IT corridor.",
        "address": "Madhapur, Hyderabad",
    },
    {
        "name": "Golconda Sound and Light Show",
        "category": "Entertainment",
        "area_name": "Golconda",
        "zone": "West",
        "description": "Night history show that brings Golconda Fort to life through narration and lights.",
        "address": "Golconda Fort, Hyderabad",
    },
    {
        "name": "Chilkur Balaji Temple",
        "category": "Religious",
        "area_name": "Gandipet",
        "zone": "West",
        "description": "Famous temple known as Visa Balaji, a major city-edge pilgrimage destination.",
        "address": "Chilkur, Hyderabad",
    },
    {
        "name": "Osman Sagar Bund Walk",
        "category": "Lakes & Waterfront",
        "area_name": "Gandipet",
        "zone": "West",
        "description": "Long scenic dam-side walk with sunset views over the reservoir.",
        "address": "Gandipet, Hyderabad",
    },
    {
        "name": "Ramoji Film City Studio Tour",
        "category": "Entertainment",
        "area_name": "Hayathnagar",
        "zone": "East",
        "description": "Behind-the-scenes studio experience at the city’s major film complex.",
        "address": "Hayathnagar, Hyderabad",
    },
    {
        "name": "Medak Cathedral",
        "category": "Religious",
        "area_name": "Medak",
        "zone": "North",
        "description": "Historic Gothic cathedral that works well as a city-region day trip.",
        "address": "Medak Town, Telangana",
    },
    {
        "name": "Sanghi Temple",
        "category": "Religious",
        "area_name": "Patancheru",
        "zone": "West",
        "description": "Large hilltop temple complex with strong regional draw and city-edge access.",
        "address": "Sanghi Nagar, Hyderabad",
    },
    {
        "name": "Mir Alam Tank",
        "category": "Lakes & Waterfront",
        "area_name": "Hyderabad City",
        "zone": "South",
        "description": "Historic reservoir near the zoo with bund views and local walking space.",
        "address": "Mir Alam Tank Road, Hyderabad",
    },
    {
        "name": "Begum Bazaar",
        "category": "Shopping",
        "area_name": "Abids",
        "zone": "Central",
        "description": "Large wholesale market famous for dry fruits, spices, household goods and crowd energy.",
        "address": "Begum Bazaar Road, Hyderabad",
    },
    {
        "name": "Mozamjahi Market",
        "category": "Shopping",
        "area_name": "Nampally",
        "zone": "Central",
        "description": "Iconic circular market from the Nizam era with fresh produce and heritage character.",
        "address": "Nampally, Hyderabad",
    },
    {
        "name": "Laad Bazaar Pearl Lane",
        "category": "Shopping",
        "area_name": "Charminar Area",
        "zone": "South",
        "description": "Traditional market lane for bangles, pearls and old-city style browsing.",
        "address": "Near Charminar, Hyderabad",
    },
    {
        "name": "Cyber Towers Walk",
        "category": "Entertainment",
        "area_name": "Hitechcity",
        "zone": "West",
        "description": "IT corridor landmark and an easy way to anchor the modern Hyderabad skyline experience.",
        "address": "HITEC City, Hyderabad",
    },
    {
        "name": "Begumpet Heritage Drive",
        "category": "Heritage",
        "area_name": "Begumpet",
        "zone": "Central",
        "description": "Art deco and colonial-era streetscape around the old airport and central corridors.",
        "address": "Begumpet, Hyderabad",
    },
    {
        "name": "Tank Bund Statue Walk",
        "category": "Nature & Parks",
        "area_name": "Hussain Sagar",
        "zone": "Central",
        "description": "Promenade route along the lake with statue lineups and sunset views.",
        "address": "Tank Bund, Hyderabad",
    },
]


def build_fallback_records(cursor):
    records = []
    for item in FALLBACK_PLACES:
        area_id = ensure_area(cursor, item["area_name"], item["zone"])
        records.append({
            "name": item["name"],
            "category": item["category"],
            "rating": 4.2,
            "area_id": area_id,
            "time_required": TIME_REQUIRED_BY_CATEGORY.get(item["category"], 1.5),
            "description": item["description"],
            "highlights": item["name"],
            "entry_fee_indian": 0.0,
            "entry_fee_foreign": 0.0,
            "best_time": "Year-round",
            "timings": "Check locally",
            "address": item["address"],
            "latitude": None,
            "longitude": None,
            "google_maps_url": build_maps_url(item["name"], item["address"], item["area_name"]),
            "tips": "Offline fallback record used when map API is unavailable.",
            "nearest_metro": "Check locally",
            "is_must_see": 0,
            "is_free": 1,
        })
    return records


def run():
    if not DB_PASS:
        raise RuntimeError("DB_PASSWORD missing in environment. Set it in .env")

    print("[1/4] Fetching OSM Hyderabad places...")
    try:
        elements = fetch_osm_elements()
        print(f"      Retrieved elements: {len(elements)}")
    except Exception as fetch_err:
        print(f"      OSM unavailable, using fallback city list: {fetch_err}")
        elements = []

    print("[2/4] Transforming and filtering data...")
    seen_names = set()
    transformed = []
    for el in elements:
        tags = el.get("tags", {})
        name = normalize_name(tags.get("name", ""))
        if not name:
            continue
        key = name.lower()
        if key in seen_names:
            continue

        category = detect_category(tags)
        if not category:
            continue

        seen_names.add(key)
        transformed.append((el, tags, name, category))

    print(f"      Candidate unique places: {len(transformed)}")

    if not transformed:
        print("      No OSM rows found; falling back to curated city landmarks.")

    print("[3/4] Upserting into MySQL...")
    db = connect_db()
    cursor = db.cursor()

    inserted_or_updated = 0
    for el, tags, _name, category in transformed:
        area_name = infer_area(tags)
        zone = infer_zone(tags)
        area_id = ensure_area(cursor, area_name, zone)
        place = build_place_record(el, area_id, area_name, category)
        try:
            upsert_place(cursor, place)
            inserted_or_updated += 1
        except mysql.connector.Error:
            # Skip any bad rows but continue processing citywide data.
            continue

    if inserted_or_updated == 0:
        fallback_records = build_fallback_records(cursor)
        for place in fallback_records:
            try:
                upsert_place(cursor, place)
                inserted_or_updated += 1
            except mysql.connector.Error:
                continue

    db.commit()
    cursor.close()
    db.close()

    print(f"[4/4] Completed. Places upserted: {inserted_or_updated}")
    print("      Tip: Re-run this script anytime to refresh and expand data coverage.")


if __name__ == "__main__":
    start = time.time()
    run()
    print(f"Done in {time.time() - start:.1f}s")
