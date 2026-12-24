from fastapi import FastAPI
from database import db
from fastapi.middleware.cors import CORSMiddleware
from datetime import datetime, timezone
from pydantic import BaseModel

app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def home():
    return {"message": "GeoGuide backend is running!"}


@app.get("/places")
def get_places(category: str = None):
    if category:
        places = db["Places"].find({"category": category})
    else:
        places = db["Places"].find()

    result = []

    for place in places:
        place["_id"] = str(place["_id"])
        result.append(place)

    return result

@app.get("/places/nearby")
def get_nearby_places(
    lat: float, 
    lng: float, 
    maxDistance: int = 20000, 
    limit: int = 5, 
    category: str = None
):
    print(f"--> RECEIVED FROM FLUTTER: lat={lat}, lng={lng}, maxDistance={maxDistance}")
    pipeline = [
        {
            "$geoNear": {
                "near": {
                    "type": "Point",
                    "coordinates": [lng, lat]
                },
                "distanceField": "distance_km",
                "distanceMultiplier": 0.001,
                "maxDistance": maxDistance,
                "spherical": True
            }
        },
        {
            "$sort": {"distance_km": 1}
        }
    ]

    # Only filter if a valid category is provided and isn't "all"
    if category and category.lower() not in ["all", "null", ""]:
        pipeline.append({"$match": {"category": category}})
        
    pipeline.append({"$limit": limit})

    results = list(db.Places.aggregate(pipeline))
    
    # Safely convert ObjectIds to strings so FastAPI serializes them without crashing
    for doc in results:
        if "_id" in doc:
            doc["_id"] = str(doc["_id"])
            
    return results
events_col = db["navigation_events"]
events_col.create_index([("device_id", 1), ("timestamp", -1)])


class NavigateEvent(BaseModel):
    device_id: str
    place_id: str
    category: str


@app.post("/api/events/navigate", status_code=201)
def log_navigate_event(event: NavigateEvent):
    events_col.insert_one({
        "device_id": event.device_id,
        "place_id": event.place_id,
        "category": event.category,
        "timestamp": datetime.now(timezone.utc),
    })
    return {"status": "logged"}


@app.get("/api/recommendations/for-you")
def get_for_you(
    device_id: str,
    lat: float,
    lng: float,
    maxDistance: int = 20000,
    limit: int = 10,
):
    events = list(
        events_col.find({"device_id": device_id}).sort("timestamp", -1)
    )

    if len(events) < 3:
        return {
            "mode": "cold_start",
            "event_count": len(events),
            "items": [],
        }

    now = datetime.now(timezone.utc)
    weights = {}
    for ev in events:
        ts = ev["timestamp"]
        if ts.tzinfo is None:
            ts = ts.replace(tzinfo=timezone.utc)
        days_ago = max((now - ts).total_seconds() / 86400.0, 0.0)
        decay = 0.5 ** (days_ago / 7.0)
        cat = ev.get("category", "")
        weights[cat] = weights.get(cat, 0.0) + decay

    total_weight = sum(weights.values()) or 1.0
    affinity = {cat: w / total_weight for cat, w in weights.items()}

    pipeline = [
        {
            "$geoNear": {
                "near": {"type": "Point", "coordinates": [lng, lat]},
                "distanceField": "distance_km",
                "distanceMultiplier": 0.001,
                "maxDistance": maxDistance,
                "spherical": True,
            }
        },
        {"$limit": 50},
    ]

    candidates = list(db.Places.aggregate(pipeline))
    max_km = max(maxDistance / 1000.0, 1.0)

    scored = []
    for doc in candidates:
        doc["_id"] = str(doc["_id"])
        cat = doc.get("category", "")
        dist = doc.get("distance_km", max_km)

        cat_score = affinity.get(cat, 0.0)
        prox_score = max(0.0, 1.0 - (dist / max_km))
        final_score = round(0.65 * cat_score + 0.35 * prox_score, 4)

        doc["score"] = final_score
        if cat_score > 0:
            doc["reason"] = f"Matches your {cat} taps · {dist:.1f} km away"
        else:
            doc["reason"] = f"Nearby pick · {dist:.1f} km away"

        scored.append(doc)

    scored.sort(key=lambda x: x["score"], reverse=True)

    return {
        "mode": "personalized",
        "event_count": len(events),
        "items": scored[:limit],
    }


@app.delete("/api/events/reset")
def reset_events(device_id: str):
    result = events_col.delete_many({"device_id": device_id})
    return {"status": "reset", "deleted_count": result.deleted_count}
if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)