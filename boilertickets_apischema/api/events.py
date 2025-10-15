# dummy api handler for user story #10. 
# ** DISCLAIMER **
# Chris, Oct 14 2025
# This is a placeholder Event API for demonstration purposes.
# Later, this will connect to the real database.

from fastapi import APIRouter, HTTPException, Query
from datetime import datetime
from typing import List, Optional
from math import radians, sin, cos, sqrt, atan2

def haversine(lat1, lon1, lat2, lon2):
    """Calculate distance between two points on Earth (in meters)."""
    R = 6371000  # Earth radius in meters
    phi1, phi2 = radians(lat1), radians(lat2)
    dphi = radians(lat2 - lat1)
    dlambda = radians(lon2 - lon1)
    a = sin(dphi/2)**2 + cos(phi1)*cos(phi2)*sin(dlambda/2)**2
    return 2 * R * atan2(sqrt(a), sqrt(1 - a))


router = APIRouter()

# dummy DB (expanded with location data)
events = [
    {"name": "Purdue Homecoming", "date": "2025-10-25T18:00:00Z",
     "lat": 40.4240, "lon": -86.9290},
    {"name": "Football vs. IU", "date": "2025-11-05T19:00:00Z",
     "lat": 40.4237, "lon": -86.9212},
    {"name": "Friday Night with the Boys", "date": "2025-12-12T20:00:00Z",
     "lat": 40.4250, "lon": -86.9280},
    {"name": "YoungBoy Concert in Chicago", "date": "2026-04-10T17:00:00Z",
     "lat": 41.8781, "lon": -87.6298},
    {"name": "Workshop", "date": "2026-06-07T18:30:00Z",
     "lat": 40.4300, "lon": -86.9200},
]

@router.get("/events")
def get_events(
    name: Optional[str] = Query(None, description="Search by event name"),
    lat: Optional[float] = Query(None, description="User latitude"),
    lon: Optional[float] = Query(None, description="User longitude"),
    radiusMeters: Optional[int] = Query(None, description="Radius in meters"),
    startDate: Optional[str] = Query(None, description="Start date (ISO format)"),
    endDate: Optional[str] = Query(None, description="End date (ISO format)")
):
    """
    Returns a filtered list of events.
    - name → partial search
    - startDate/endDate → filter by date range
    - lat/lon/radiusMeters → filter by distance
    """

    filtered_events = events

    # filter by name
    if name:
        filtered_events = [
            e for e in filtered_events if name.lower() in e["name"].lower()
        ]

    # filter by date range
    if startDate and endDate:
        try:
            start = datetime.fromisoformat(startDate.split(".")[0])
            end = datetime.fromisoformat(endDate.split(".")[0])
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid date format")

        filtered_events = [
            e for e in filtered_events
            if start <= datetime.fromisoformat(e["date"].replace("Z", "")) <= end
        ]

    # filter by location (if lat, lon, and radiusMeters are provided)
    if lat is not None and lon is not None and radiusMeters is not None:
        temp = []
        for e in filtered_events:
            distance = haversine(lat, lon, e["lat"], e["lon"])
            if distance <= radiusMeters:
                # Copy event dict and append distance
                event_copy = e.copy()
                event_copy["distanceMeters"] = round(distance, 1)
                temp.append(event_copy)
        filtered_events = temp
    else:
        # If no lat/lon provided, still include events with distance (None)
        for e in filtered_events:
            e["distanceMeters"] = None


    return {"count": len(filtered_events), "events": filtered_events}
