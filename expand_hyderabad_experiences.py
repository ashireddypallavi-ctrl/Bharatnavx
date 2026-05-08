#!/usr/bin/env python3
"""
Generate a broad set of Hyderabad tourism experiences across the city.

This complements the curated tourism dataset by adding area-based walks,
food trails, heritage loops, and city drives that make the app feel much more
complete and citywide.
"""

import os
from typing import List, Dict

import mysql.connector
from dotenv import load_dotenv
from urllib.parse import quote_plus

load_dotenv()

DB_HOST = "localhost"
DB_USER = "root"
DB_PASS = os.getenv("DB_PASSWORD")
DB_NAME = "hyderabad_tourism"

TIME_REQUIRED_BY_CATEGORY = {
    "Heritage": 1.5,
    "Religious": 1.0,
    "Museum": 1.5,
    "Food & Dining": 1.0,
    "Nature & Parks": 1.5,
    "Shopping": 1.5,
    "Entertainment": 2.0,
    "Lakes & Waterfront": 1.5,
}

EXPERIENCE_CLUSTERS = [
    {
        "area_name": "Charminar Area",
        "zone": "South",
        "address": "Charminar, Hyderabad",
        "items": [
            ("Charminar Sunrise Heritage Walk", "Heritage", "Slow walk through the Charminar lanes, monuments and old bazaar rhythm."),
            ("Charminar Pearl Bazaar Trail", "Shopping", "Patherghatti and Laad Bazaar shopping loop for pearls, bangles and craft browsing."),
            ("Charminar Evening Food Crawl", "Food & Dining", "A compact food crawl covering chai, biryani, haleem and old-city desserts."),
        ],
    },
    {
        "area_name": "Old City",
        "zone": "South",
        "address": "Old City, Hyderabad",
        "items": [
            ("Old City Sufi Trail", "Religious", "Visit dargahs and spiritual stops that shape the city’s older culture."),
            ("Old City Museum Circuit", "Museum", "A short circuit linking heritage museums and palace interiors."),
            ("Old City Heritage Photography Walk", "Heritage", "Photogenic courtyards, streets and facades with classic Hyderabad character."),
        ],
    },
    {
        "area_name": "Banjara Hills",
        "zone": "West",
        "address": "Banjara Hills, Hyderabad",
        "items": [
            ("Banjara Hills Luxury Dining Loop", "Food & Dining", "Dinner crawl with premium restaurants and rooftop dining options."),
            ("Banjara Hills Road No 12 Cafe Hop", "Food & Dining", "Casual cafe trail through one of the city’s most popular restaurant stretches."),
            ("Banjara Hills Boutique Shopping Walk", "Shopping", "Upscale boutiques, salons and shopping stops with a relaxed city vibe."),
        ],
    },
    {
        "area_name": "Jubilee Hills",
        "zone": "West",
        "address": "Jubilee Hills, Hyderabad",
        "items": [
            ("Jubilee Hills KBR Morning Walk", "Nature & Parks", "A calm early-morning walking route around the city forest edge."),
            ("Jubilee Hills Film Nagar Drive", "Entertainment", "A slow drive through the Telugu film district and production offices."),
            ("Jubilee Hills Road No 36 Cafe Run", "Food & Dining", "Cafe run and dessert stops around one of Hyderabad’s most premium roads."),
        ],
    },
    {
        "area_name": "Madhapur",
        "zone": "West",
        "address": "Madhapur, Hyderabad",
        "items": [
            ("Madhapur Durgam Cheruvu Bridge Walk", "Nature & Parks", "A scenic bridge walk with lake reflections and skyline views."),
            ("Madhapur Shilparamam Crafts Trail", "Entertainment", "Artisan stalls, culture shows and gift browsing near the IT corridor."),
            ("Madhapur IT Corridor Food Loop", "Food & Dining", "Modern restaurant loop for office crowd lunches and dinners."),
        ],
    },
    {
        "area_name": "Gachibowli",
        "zone": "West",
        "address": "Gachibowli, Hyderabad",
        "items": [
            ("Gachibowli Financial District Skyline Walk", "Nature & Parks", "A city skyline walk through the glass tower district."),
            ("Gachibowli Corporate Lunch Trail", "Food & Dining", "Food stops and lunch spots around the business corridor."),
            ("Gachibowli Kokapet Lake Drive", "Lakes & Waterfront", "Peaceful drive and lake stop on the city’s western edge."),
        ],
    },
    {
        "area_name": "Financial District",
        "zone": "West",
        "address": "Financial District, Hyderabad",
        "items": [
            ("Financial District Skyline Drive", "Nature & Parks", "Evening drive through the tallest tower cluster in the city."),
            ("Financial District Cafe and Lunch Loop", "Food & Dining", "Quick business-lunch circuit with modern cafes and restaurants."),
            ("Financial District ORR Sunset Stop", "Lakes & Waterfront", "A short sunset stop around the Outer Ring Road view belt."),
        ],
    },
    {
        "area_name": "Secunderabad",
        "zone": "North",
        "address": "Secunderabad, Hyderabad",
        "items": [
            ("Secunderabad Clock Tower Heritage Walk", "Heritage", "Classic cantonment walk with colonial-era architecture and road views."),
            ("Secunderabad Paradise Biryani Run", "Food & Dining", "A food-focused loop built around the city’s famous biryani stop."),
            ("Secunderabad Railway Station Facade Tour", "Heritage", "A look at the station frontage and transport heritage of the twin city."),
        ],
    },
    {
        "area_name": "Nampally",
        "zone": "Central",
        "address": "Nampally, Hyderabad",
        "items": [
            ("Nampally Museum and Gardens Circuit", "Museum", "A neat circuit linking the museum, gardens and heritage halls."),
            ("Nampally Book Bazaar Walk", "Shopping", "Book market browsing, academic stores and old-school city commerce."),
            ("Nampally Public Gardens Evening Loop", "Nature & Parks", "A relaxed evening loop with garden paths and heritage buildings."),
        ],
    },
    {
        "area_name": "Hussain Sagar",
        "zone": "Central",
        "address": "Tank Bund, Hyderabad",
        "items": [
            ("Tank Bund Lakefront Walk", "Lakes & Waterfront", "A long lakeside walk with the water on one side and city life on the other."),
            ("Tank Bund Buddha Boat Ride", "Religious", "Boat ride to the Buddha statue and lake centre viewpoints."),
            ("Tank Bund Statue Trail", "Nature & Parks", "A promenade trail along the statue line and sunset viewpoints."),
        ],
    },
    {
        "area_name": "LB Nagar",
        "zone": "East",
        "address": "LB Nagar, Hyderabad",
        "items": [
            ("LB Nagar Zoo Evening Circuit", "Nature & Parks", "A zoo and lake-side evening circuit on the eastern side."),
            ("LB Nagar Market Walk", "Shopping", "A practical market and street-shopping walk through the suburb."),
            ("LB Nagar Lakefront Walk", "Lakes & Waterfront", "Neighbourhood lake walk for a calm local routine."),
        ],
    },
    {
        "area_name": "Shamshabad",
        "zone": "South",
        "address": "Shamshabad, Hyderabad",
        "items": [
            ("Shamshabad Airport Corridor Drive", "Entertainment", "A modern city-edge drive around the airport and commercial strip."),
            ("Shamshabad Farm and Market Trail", "Shopping", "A local market trail with village edge produce and road-side stores."),
            ("Shamshabad Sunset Lake Drive", "Lakes & Waterfront", "A scenic lake drive with wide-open sunset skies."),
        ],
    },
    {
        "area_name": "Hayathnagar",
        "zone": "East",
        "address": "Hayathnagar, Hyderabad",
        "items": [
            ("Hayathnagar Ramoji Studio Experience", "Entertainment", "A full studio-day experience with film sets and attractions."),
            ("Hayathnagar Weekend Village Trail", "Shopping", "Local village-market browsing and roadside snacks on the outskirts."),
            ("Hayathnagar Reservoir Drive", "Lakes & Waterfront", "A countryside drive with reservoir and rural views."),
        ],
    },
    {
        "area_name": "Kukatpally",
        "zone": "North",
        "address": "Kukatpally, Hyderabad",
        "items": [
            ("Kukatpally IKEA Food Court Loop", "Food & Dining", "An easy family-friendly food and shopping stop."),
            ("Kukatpally Mall Marathon", "Shopping", "A mall-hopping route through the suburb’s biggest retail stops."),
            ("Kukatpally Colony Market Walk", "Shopping", "A local market walk for everyday city life and street shopping."),
        ],
    },
    {
        "area_name": "Kondapur",
        "zone": "West",
        "address": "Kondapur, Hyderabad",
        "items": [
            ("Kondapur Botanical Garden Trail", "Nature & Parks", "A plant-focused walking trail with green spaces and long paths."),
            ("Kondapur Farmers Market Loop", "Shopping", "Weekend market loop for fresh produce and local goods."),
            ("Kondapur Kothaguda Food Street", "Food & Dining", "A lively food street route with many casual dining options."),
        ],
    },
    {
        "area_name": "Gandipet",
        "zone": "West",
        "address": "Gandipet, Hyderabad",
        "items": [
            ("Gandipet Chilkur Temple Circuit", "Religious", "Temple and lake circuit for a calm spiritual day trip."),
            ("Gandipet Osman Sagar Sunset Drive", "Lakes & Waterfront", "A sunset drive with reservoir views and open landscape."),
            ("Gandipet Nature Trail", "Nature & Parks", "A relaxed edge-of-city nature walk with green views."),
        ],
    },
    {
        "area_name": "Ameerpet",
        "zone": "Central",
        "address": "Ameerpet, Hyderabad",
        "items": [
            ("Ameerpet Metro Connect Walk", "Nature & Parks", "A practical walk linking the metro, coaching hubs and retail stretches."),
            ("Ameerpet Coaching Hub Cafe Trail", "Food & Dining", "Budget-friendly food and tea stop route around the coaching belt."),
            ("Ameerpet City Center Shopping Run", "Shopping", "A quick city-center shopping route with dense local commerce."),
        ],
    },
    {
        "area_name": "Begumpet",
        "zone": "Central",
        "address": "Begumpet, Hyderabad",
        "items": [
            ("Begumpet Heritage Drive", "Heritage", "A drive across old airport and colonial-era city fragments."),
            ("Begumpet Golf Club Morning", "Entertainment", "A green early-morning route around the golf club edge."),
            ("Begumpet Raj Bhavan Garden Loop", "Nature & Parks", "Garden-side walking route around the official residence zone."),
        ],
    },
    {
        "area_name": "Mehdipatnam",
        "zone": "South",
        "address": "Mehdipatnam, Hyderabad",
        "items": [
            ("Mehdipatnam Tolichowki Biryani Trail", "Food & Dining", "A biryani-focused route through the western food belt."),
            ("Mehdipatnam Bus Station Market Walk", "Shopping", "A busy market walk around one of the city’s biggest transport hubs."),
            ("Mehdipatnam Kabab Lane Night Run", "Food & Dining", "An evening route for kababs, grills and late-night food."),
        ],
    },
    {
        "area_name": "Dilsukhnagar",
        "zone": "East",
        "address": "Dilsukhnagar, Hyderabad",
        "items": [
            ("Dilsukhnagar Street Food Crawl", "Food & Dining", "Street food route with local snack shops and chai stalls."),
            ("Dilsukhnagar Market Loop", "Shopping", "Everyday market circuit for clothing, electronics and groceries."),
            ("Dilsukhnagar Lake Walk", "Lakes & Waterfront", "A local lake-side walk that softens the dense city pace."),
        ],
    },
    {
        "area_name": "Medak",
        "zone": "North",
        "address": "Medak District, Telangana",
        "items": [
            ("Medak Cathedral Day Trip", "Religious", "A full-day devotional and heritage trip to the cathedral."),
            ("Medak Fort Trail", "Heritage", "A hill-fort heritage walk with wide views and history."),
            ("Medak Rural Heritage Circuit", "Nature & Parks", "A countryside circuit for villages, fields and heritage stops."),
        ],
    },
    {
        "area_name": "Patancheru",
        "zone": "West",
        "address": "Patancheru, Hyderabad",
        "items": [
            ("Patancheru Sanghi Temple Hill Drive", "Religious", "A temple hill drive with strong devotional and scenic appeal."),
            ("Patancheru Industrial Heritage Walk", "Heritage", "A route through the industrial edge that still reflects the city’s growth story."),
            ("Patancheru Reservoir Trail", "Lakes & Waterfront", "A reservoir-side trail for a quieter west-edge outing."),
        ],
    },
    {
        "area_name": "Alwal",
        "zone": "North",
        "address": "Alwal, Hyderabad",
        "items": [
            ("Alwal Cantonment Heritage Drive", "Heritage", "A calm drive through historic cantonment streets and old buildings."),
            ("Alwal Irani Chai Morning Trail", "Food & Dining", "A simple morning loop for chai, biscuits and local chatter."),
            ("Alwal Lake Birdwatch Walk", "Nature & Parks", "A lake walk with birdwatching and quiet suburb vibes."),
        ],
    },
    {
        "area_name": "Tarnaka",
        "zone": "East",
        "address": "Tarnaka, Hyderabad",
        "items": [
            ("Tarnaka Osmania Campus Walk", "Heritage", "A heritage walk through the university campus and surrounding roads."),
            ("Tarnaka Heritage and Cafe Loop", "Food & Dining", "Campus-side cafes and daily-life stops in a student-heavy zone."),
            ("Tarnaka Station Heritage Drive", "Heritage", "A transport-oriented heritage drive around the station area."),
        ],
    },
    {
        "area_name": "Keesara",
        "zone": "East",
        "address": "Keesara, Hyderabad",
        "items": [
            ("Keesara Gutta Sunrise Pilgrimage", "Religious", "Early-morning temple visit with sunrise and hill views."),
            ("Keesara Fort Ruins Walk", "Heritage", "A heritage walk through rocky fort ruins and historic structures."),
            ("Keesara Weekend Nature Drive", "Nature & Parks", "A weekend drive beyond the city for a quieter countryside feel."),
        ],
    },
]


def connect_db():
    return mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        charset="utf8mb4",
    )


def ensure_area(cursor, area_name: str, zone: str) -> int:
    cursor.execute("SELECT id FROM areas WHERE area_name=%s", (area_name,))
    row = cursor.fetchone()
    if row:
        return row[0]

    cursor.execute(
        "INSERT INTO areas (area_name, zone, description) VALUES (%s, %s, %s)",
        (area_name, zone, f"Expanded city experience cluster in {zone} Hyderabad"),
    )
    return cursor.lastrowid


def build_maps_url(name: str, address: str, area_name: str) -> str:
    query = " ".join([part for part in [name, address, area_name, "Hyderabad"] if part])
    return f"https://www.google.com/maps/search/?api=1&query={quote_plus(query)}"


def upsert_place(cursor, place: Dict):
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
        google_maps_url = VALUES(google_maps_url)
    """
    cursor.execute(sql, place)


def build_records(cursor) -> List[Dict]:
    records = []
    for cluster in EXPERIENCE_CLUSTERS:
        area_id = ensure_area(cursor, cluster["area_name"], cluster["zone"])
        for name, category, description in cluster["items"]:
            records.append({
                "name": name,
                "category": category,
                "rating": 4.4,
                "area_id": area_id,
                "time_required": TIME_REQUIRED_BY_CATEGORY.get(category, 1.5),
                "description": description,
                "highlights": cluster["area_name"],
                "entry_fee_indian": 0.0,
                "entry_fee_foreign": 0.0,
                "best_time": "Year-round",
                "timings": "Check locally",
                "address": cluster["address"],
                "latitude": None,
                "longitude": None,
                "google_maps_url": build_maps_url(name, cluster["address"], cluster["area_name"]),
                "tips": "Expanded experiential listing for Hyderabad coverage.",
                "nearest_metro": "Check locally",
                "is_must_see": 0,
                "is_free": 1,
            })
    return records


def run():
    if not DB_PASS:
        raise RuntimeError("DB_PASSWORD missing. Set it in .env before running this script.")

    db = connect_db()
    cursor = db.cursor()
    records = build_records(cursor)

    inserted = 0
    for record in records:
        try:
            upsert_place(cursor, record)
            inserted += 1
        except mysql.connector.Error:
            continue

    db.commit()
    cursor.execute("SELECT COUNT(*) FROM tourist_places")
    total_places = cursor.fetchone()[0]
    cursor.execute("SELECT COUNT(*) FROM areas")
    total_areas = cursor.fetchone()[0]
    cursor.close()
    db.close()

    print(f"Expanded listings upserted: {inserted}")
    print(f"Tourist places total: {total_places}")
    print(f"Area total: {total_areas}")


if __name__ == "__main__":
    run()
