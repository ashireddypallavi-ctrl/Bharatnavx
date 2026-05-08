from functools import wraps
from auth import auth, login_required
from flask import Flask, render_template, request, jsonify, session, redirect, url_for
from flask import send_from_directory
import mysql.connector
from collections import defaultdict
from dotenv import load_dotenv
import os
import csv
from datetime import timedelta
from urllib.parse import quote_plus

from security import generate_csrf_token, validate_csrf_request

load_dotenv()
app = Flask(__name__)
app_env = os.getenv("FLASK_DEBUG", "0")
app.secret_key = os.getenv("SECRET_KEY")
if not app.secret_key:
    app.secret_key = os.urandom(32).hex()
    print("[BharatNavX] SECRET_KEY not set; using a temporary development key. Set SECRET_KEY in .env for production.")

app.config.update(
    SESSION_COOKIE_HTTPONLY=True,
    SESSION_COOKIE_SAMESITE="Lax",
    SESSION_COOKIE_SECURE=os.getenv("SESSION_COOKIE_SECURE", "0") == "1",
    PERMANENT_SESSION_LIFETIME=timedelta(days=7),
)


def _mysql_connection_kwargs(db_name: str) -> dict:
    """Build DB kwargs that support local TCP and Cloud SQL unix sockets."""
    db_unix_socket = os.getenv("DB_UNIX_SOCKET", "").strip()
    db_host = os.getenv("DB_HOST", "127.0.0.1")
    db_port = int(os.getenv("DB_PORT", "3306"))
    db_user = os.getenv("DB_USER", "root")
    db_pass = os.getenv("DB_PASSWORD")

    kwargs = {
        "user": db_user,
        "password": db_pass,
        "database": db_name,
        "charset": "utf8mb4",
    }
    if db_unix_socket:
        kwargs["unix_socket"] = db_unix_socket
    else:
        kwargs["host"] = db_host
        kwargs["port"] = db_port
    return kwargs


@app.route("/favicon.ico")
def favicon():
    return send_from_directory(os.path.join(app.root_path, "static", "images"), "favicon.svg", mimetype="image/svg+xml")


@app.route("/apple-touch-icon.png")
def apple_touch_icon():
    return send_from_directory(os.path.join(app.root_path, "static", "images"), "favicon.svg", mimetype="image/svg+xml")

def admin_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if not session.get('is_admin'):
            return "Access Denied: Admins Only", 403
        return f(*args, **kwargs)
    return decorated_function

app.register_blueprint(auth)


@app.before_request
def csrf_protect():
    validate_csrf_request(exempt_prefixes=("/api/",))

DB_TOURISM = os.getenv("DB_TOURISM", "hyderabad_tourism")
DB_AUTH = os.getenv("DB_AUTH", "bharatnavx_auth")

def get_db(db_name=DB_TOURISM):
    return mysql.connector.connect(**_mysql_connection_kwargs(db_name))


def build_maps_url(name: str = "", address: str = "", area_name: str = "") -> str:
    query_parts = [part for part in [name, address, area_name, "Hyderabad"] if part]
    query = " ".join(query_parts)
    return f"https://www.google.com/maps/search/?api=1&query={quote_plus(query)}"


def build_day_route_url(day_places: list) -> str:
    """Build Google Maps directions URL with waypoints for a day's itinerary."""
    if not day_places:
        return ""

    stops = []
    for p in day_places:
        label = " ".join(part for part in [p.get("name", ""), p.get("address", ""), p.get("area_name", ""), "Hyderabad"] if part)
        if label:
            stops.append(label)

    if not stops:
        return ""

    if len(stops) == 1:
        return f"https://www.google.com/maps/search/?api=1&query={quote_plus(stops[0])}"

    origin = quote_plus(stops[0])
    destination = quote_plus(stops[-1])
    waypoints = "|".join(quote_plus(s) for s in stops[1:-1])
    base = f"https://www.google.com/maps/dir/?api=1&origin={origin}&destination={destination}&travelmode=driving"
    if waypoints:
        base += f"&waypoints={waypoints}"
    return base

HOURS_PER_DAY = 8.0
MAX_PLACES_DAY = 5
CATEGORY_ROTATION = ["Heritage","Museum","Religious","Nature & Parks","Lakes & Waterfront","Shopping","Entertainment"]

# ── CSV DATA FOR SETTLEMENT SEARCH
csv_data = []
with open("localities_data.csv", newline="", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    for row in reader:
        try:
            csv_data.append({
                "area": row["Area"],
                "zone": row["Zone (Hyderabad Side)"],
                "rent": int(row["Rent Amount"]),
                "pg": int(row["PG Rent"]),
                "metro": row["Nearest Metro Station"],
                "hospital": row["Nearest Hospital"],
                "school": row["Nearby School"],
                "college": row["Nearby College"],
                "safety": row["Safety Status"]
            })
        except:
            continue


def get_platform_counts():
    tourist_count = 0
    area_count = 0
    locality_count = len(csv_data)

    try:
        db = get_db(DB_TOURISM)
        cursor = db.cursor()
        cursor.execute("SELECT COUNT(*) FROM tourist_places")
        tourist_count = int(cursor.fetchone()[0] or 0)
        cursor.execute("SELECT COUNT(*) FROM areas")
        area_count = int(cursor.fetchone()[0] or 0)
        try:
            cursor.execute("SELECT COUNT(*) FROM localities_data")
            locality_count = max(locality_count, int(cursor.fetchone()[0] or 0))
        except Exception:
            pass
        cursor.close()
        db.close()
    except Exception:
        pass

    return {
        "tourist_count": tourist_count,
        "area_count": area_count,
        "locality_count": locality_count,
    }


@app.context_processor
def inject_platform_counts():
    return {
        **get_platform_counts(),
        "csrf_token": generate_csrf_token,
    }

# ─────────────────────────────
# ROUTES
# ─────────────────────────────
@app.route("/")
def index():
    # If user is logged in, send to home immediately
    if session.get('user_id'):
        return redirect(url_for('home'))

    # Not logged in, redirect to login page
    return redirect(url_for('auth.login'))

@app.route("/home")
@login_required
def home():
    try:
        db = get_db(DB_TOURISM)
        cursor = db.cursor(dictionary=True)
        cursor.execute("""
            SELECT tp.*, a.area_name FROM tourist_places tp
            JOIN areas a ON tp.area_id = a.id
            WHERE tp.is_must_see = 1
            GROUP BY tp.id
            ORDER BY tp.rating DESC LIMIT 6
        """)
        featured = cursor.fetchall()
        for p in featured:
            p["rating"] = float(p["rating"] or 0)
            p["entry_fee_indian"] = float(p["entry_fee_indian"] or 0)
            p["time_required"] = float(p["time_required"] or 0)
        cursor.close()
        db.close()
        return render_template("home.html", featured_places=featured,
                               user=session.get("full_name", "Traveller"),
                               badge_name=session.get("badge_name", "Bronze Navigator"),
                               login_streak=session.get("login_streak", 1),
                               active_page="home", pg="home")
    except Exception as e:
        return f"Database Connection Error: {str(e)}"

@app.route("/locality")
@login_required
def locality():
    db = get_db()
    cursor = db.cursor(dictionary=True)
    cursor.execute("SELECT * FROM localities_data")
    raw_data = cursor.fetchall()
    all_places = []
    for row in raw_data:
        all_places.append({
            "name": row.get('Area'),
            "rent": row.get('Rent Amount', 0),
            "safety": row.get('Safety Rating (1-10)', 0),
            "description": row.get('Police Patrol Status', 'Residential Area')
        })
    cursor.close()
    db.close()
    return render_template("locality.html", all_places=all_places)

# ── SETTLE.HTML SEARCH ROUTE (CSV BASED)
@app.route("/search")
def search():
    t = request.args.get("type", "rent")
    area = request.args.get("area", "").lower().strip()
    budget = request.args.get("budget", "").strip()
    try:
        budget = int(budget) if budget else None
    except:
        budget = None

    results = []
    for item in csv_data:
        price = item["pg"] if t == "pg" else item["rent"]
        if area and area not in item["area"].lower():
            continue
        if budget and price > budget:
            continue
        results.append({
            "area": item["area"],
            "zone": item["zone"],
            "price": price,
            "rent": item["rent"],
            "pg": item["pg"],
            "metro": item["metro"],
            "hospital": item["hospital"],
            "school": item["school"],
            "college": item["college"],
            "safety": item["safety"],
            "type": t
        })
    return jsonify(results)

@app.route("/tour")
@login_required
def tour_input():
    db = get_db(DB_TOURISM); cursor = db.cursor(dictionary=True)
    cursor.execute("""
        SELECT tp.id, tp.name, tp.category, tp.rating, tp.time_required, a.area_name
        FROM tourist_places tp JOIN areas a ON tp.area_id = a.id
        WHERE tp.is_must_see = 1 ORDER BY tp.rating DESC LIMIT 8
    """)
    must_see = cursor.fetchall()
    cursor.execute("""
        SELECT tp.id, tp.name, tp.category, a.area_name
        FROM tourist_places tp JOIN areas a ON tp.area_id = a.id
        WHERE tp.is_free = 1 ORDER BY tp.rating DESC LIMIT 6
    """)
    free_places = cursor.fetchall()
    cursor.close(); db.close()
    for p in must_see:
        p["rating"] = float(p["rating"])
        p["time_required"] = float(p["time_required"])
    return render_template("tour_input.html", must_see=must_see, free_places=free_places,
                           user=session.get("full_name", session.get("username", "Traveller")),
                           active_page="tour", pg="tour")

@app.route("/admin/dashboard")
@admin_required
def admin_dashboard():
    db_users = mysql.connector.connect(**_mysql_connection_kwargs(DB_AUTH))
    cursor_users = db_users.cursor(dictionary=True)
    cursor_users.execute("SELECT id, username, email, is_admin FROM users")
    all_users = cursor_users.fetchall()
    cursor_users.close(); db_users.close()

    db_tourism = mysql.connector.connect(**_mysql_connection_kwargs(DB_TOURISM))
    cursor_tourism = db_tourism.cursor(dictionary=True)
    cursor_tourism.execute("SELECT id, name, category, rating FROM tourist_places")
    all_places = cursor_tourism.fetchall()
    cursor_tourism.execute("SELECT * FROM localities_data")
    all_localities = cursor_tourism.fetchall()
    cursor_tourism.close(); db_tourism.close()
    return render_template("admin.html", users=all_users, places=all_places, localities=all_localities)

@app.route("/admin/update_locality/<int:row_id>", methods=["POST"])
@admin_required
def update_locality(row_id):
    new_rent = request.form.get("rent_amount")
    new_safety = request.form.get("safety_rating")
    db = mysql.connector.connect(**_mysql_connection_kwargs(DB_TOURISM))
    cursor = db.cursor()
    cursor.execute("UPDATE localities_data SET `Rent Amount`=%s, `Safety Rating (1-10)`=%s WHERE id=%s",
                   (new_rent, new_safety, row_id))
    db.commit(); cursor.close(); db.close()
    return redirect(url_for("admin_dashboard"))

@app.route("/admin/delete_user/<int:user_id>", methods=["POST"])
@admin_required
def delete_user(user_id):
    db_users = mysql.connector.connect(**_mysql_connection_kwargs(DB_AUTH))
    cursor = db_users.cursor()
    try:
        cursor.execute("DELETE FROM users WHERE id=%s", (user_id,))
        db_users.commit()
    except Exception as e:
        print(f"Error deleting user: {e}")
    finally:
        cursor.close(); db_users.close()
    return redirect(url_for("admin_dashboard"))

@app.route("/api/search")
def api_search():
    q = request.args.get("q","").strip()
    if len(q)<2: return jsonify({"success":False,"error":"Too short"}),400
    db = get_db(DB_TOURISM); cursor = db.cursor(dictionary=True)
    cursor.execute("""
        SELECT tp.id,tp.name,tp.category,tp.rating,a.area_name
        FROM tourist_places tp JOIN areas a ON tp.area_id=a.id
        WHERE MATCH(tp.name, tp.description, tp.highlights) AGAINST(%s IN NATURAL LANGUAGE MODE)
        ORDER BY tp.rating DESC LIMIT 10
    """, (q,))
    results = cursor.fetchall()
    cursor.close(); db.close()
    for r in results: r["rating"] = float(r["rating"] or 0)
    return jsonify({"success":True,"query":q,"results":results})

@app.route("/api/chatbot", methods=["POST"])
def chatbot():
    data = request.get_json(force=True)
    msg = data.get("message","").lower().strip()
    db = get_db(DB_TOURISM); cursor = db.cursor(dictionary=True)
    search_term = f"%{msg}%"
    cursor.execute("""
        SELECT tp.name,tp.category,tp.rating,tp.entry_fee_indian,tp.timings,
               tp.address,tp.description,tp.highlights,a.area_name
        FROM tourist_places tp JOIN areas a ON tp.area_id=a.id
        WHERE tp.name LIKE %s OR tp.description LIKE %s OR tp.highlights LIKE %s
        ORDER BY tp.rating DESC LIMIT 3
    """, (search_term, search_term, search_term))
    places_found = cursor.fetchall()
    if not places_found:
        cat_map = {"heritage":"Heritage","fort":"Heritage","monument":"Heritage",
                   "palace":"Heritage","temple":"Religious","mosque":"Religious",
                   "church":"Religious","museum":"Museum","food":"Food & Dining",
                   "biryani":"Food & Dining","haleem":"Food & Dining","chai":"Food & Dining",
                   "restaurant":"Food & Dining","park":"Nature & Parks","nature":"Nature & Parks",
                   "zoo":"Nature & Parks","lake":"Lakes & Waterfront","water":"Lakes & Waterfront",
                   "shopping":"Shopping","bazaar":"Shopping","market":"Shopping",
                   "entertainment":"Entertainment","fun":"Entertainment","ride":"Entertainment"}
        cat = next((v for k,v in cat_map.items() if k in msg), None)
        if cat:
            cursor.execute("""
                SELECT tp.name,tp.category,tp.rating,tp.entry_fee_indian,tp.timings,a.area_name
                FROM tourist_places tp JOIN areas a ON tp.area_id=a.id
                WHERE tp.category=%s ORDER BY tp.rating DESC LIMIT 4
            """, (cat,))
            places_found = cursor.fetchall()
    cursor.close(); db.close()
    greetings = ["hi","hello","hey","namaste","vanakam","salaam"]
    if any(g in msg for g in greetings):
        reply = "Namaste! 🙏 I am your Hyderabad Tourism Assistant. Ask me about any place, food, monument or area in Hyderabad."
    elif "biryani" in msg or "food" in msg or "eat" in msg:
        reply = "🍛 Hyderabad is famous for its cuisine! Must-try: Paradise, Hotel Shadab, and Nimrah Café."
    elif "charminar" in msg:
        reply = "🏛️ Charminar was built in 1591. It is the heart of Old City!"
    elif "golconda" in msg:
        reply = "🏰 Golconda Fort is famous for its acoustics and the Koh-i-Noor diamond history."
    elif places_found:
        p = places_found[0]
        reply = f"📍 **{p['name']}** - Area: {p['area_name']}. Timing: {p['timings']}"
    else:
        reply = "I couldn't find specific information. Try asking about Charminar or local food!"
    return jsonify({"reply": reply, "places": places_found[:3]})

@app.route("/api/voice-query", methods=["POST"])
def voice_query():
    """Handle voice queries with intelligent Q&A"""
    try:
        from voice_qa_data import get_answer
        data = request.get_json(force=True)
        question = data.get("question", "").strip()
        
        if not question:
            return jsonify({"answer": "Sorry, I didn't catch that. Please try again."})
        
        answer = get_answer(question)
        return jsonify({"answer": answer})
    except Exception as e:
        return jsonify({"answer": "Sorry, I encountered an error. Please try again."})

@app.route("/tour/plan", methods=["POST"])
@login_required
def generate_plan_page():
    num_days = max(1, min(int(request.form.get("days", 2)), 7))
    categories = request.form.getlist("categories")
    plan = build_tour_plan(num_days, categories)
    total_places = sum(d["place_count"] for d in plan)
    free_places = sum(
        1
        for d in plan
        for place in d["places"]
        if place.get("is_free") or float(place.get("entry_fee_indian") or 0) == 0
    )
    total_hours  = round(sum(d["total_hours"] for d in plan), 1)
    return render_template("tour_results.html", plan=plan, num_days=num_days,
                           user=session.get("full_name", session.get("username", "Traveller")),
                           total_places=total_places, free_places=free_places, total_hours=total_hours,
                           active_page="tour", pg="tour")

def build_tour_plan(num_days: int, preferred: list) -> list:
    db = get_db(DB_TOURISM); cursor = db.cursor(dictionary=True)
    q = "SELECT tp.*, a.area_name, a.zone FROM tourist_places tp JOIN areas a ON tp.area_id = a.id"
    params = []
    if preferred:
        phs = ",".join(["%s"]*len(preferred))
        q += f" WHERE tp.category IN ({phs})"; params = preferred
    q += " ORDER BY tp.is_must_see DESC, tp.rating DESC"
    cursor.execute(q, params)
    all_places = cursor.fetchall(); cursor.close(); db.close()
    for p in all_places:
        for k in ["rating", "entry_fee_indian", "entry_fee_foreign", "time_required"]:
            p[k] = float(p[k] or 0)
        if not p.get("google_maps_url"):
            p["google_maps_url"] = build_maps_url(p.get("name", ""), p.get("address", ""), p.get("area_name", ""))
    food_places = [p for p in all_places if p["category"] == "Food & Dining"]
    other_places = [p for p in all_places if p["category"] != "Food & Dining"]
    cat_pools = defaultdict(list)
    for p in other_places: cat_pools[p["category"]].append(p)
    assigned, food_idx, plan = set(), 0, []
    for day_num in range(1, num_days + 1):
        day_places, day_hours = [], 0.0
        rotation = CATEGORY_ROTATION[(day_num-1)%len(CATEGORY_ROTATION):] + CATEGORY_ROTATION[:(day_num-1)%len(CATEGORY_ROTATION)]
        for cat in rotation:
            if len(day_places) >= MAX_PLACES_DAY - 1: break
            for place in cat_pools.get(cat, []):
                if place["id"] not in assigned and day_hours + place["time_required"] <= HOURS_PER_DAY:
                    day_places.append(place); day_hours += place["time_required"]; assigned.add(place["id"])
                    break
        if food_idx < len(food_places):
            f = food_places[food_idx]; day_places.append(f); day_hours += f["time_required"]; assigned.add(f["id"]); food_idx += 1

        day_route_url = build_day_route_url(day_places)
        plan.append({
            "day": day_num,
            "places": day_places,
            "total_hours": round(day_hours, 1),
            "place_count": len(day_places),
            "areas_covered": list({p["area_name"] for p in day_places}),
            "day_route_url": day_route_url
        })
    return plan

# ── OFFICIAL PAGES ──
@app.route("/privacy")
def privacy():
    return render_template("privacy.html")

@app.route("/terms")
def terms():
    return render_template("terms.html")

@app.route("/about")
def about():
    return render_template("about.html")

# ── SECURITY & PERFORMANCE HEADERS ──
@app.after_request
def set_security_headers(response):
    """Add security and performance headers to all responses"""
    response.headers['X-Content-Type-Options'] = 'nosniff'
    response.headers['X-Frame-Options'] = 'SAMEORIGIN'
    response.headers['X-XSS-Protection'] = '1; mode=block'
    response.headers['Referrer-Policy'] = 'strict-origin-when-cross-origin'
    response.headers['Permissions-Policy'] = 'geolocation=(), microphone=(), camera=()'
    response.headers['Strict-Transport-Security'] = 'max-age=31536000; includeSubDomains'
    response.headers['Cache-Control'] = 'public, max-age=3600'
    return response

# ── ROBOTS.TXT & SITEMAP ──
@app.route("/robots.txt")
def robots():
    return app.send_static_file("robots.txt")

@app.route("/sitemap.xml")
def sitemap():
    return app.send_static_file("sitemap.xml")

if __name__ == "__main__":
    app.run(
        debug=os.getenv("FLASK_DEBUG", "0") == "1",
        port=int(os.getenv("PORT", "5001")),
        host="0.0.0.0",
    )