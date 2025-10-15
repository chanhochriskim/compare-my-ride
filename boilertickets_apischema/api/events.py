# dummy api handler for user story #10. 
# ** DISCLAIMER **
# Chris, Oct 14 2025
# This is a placeholder Event API for demonstration purposes.
# Later, this will connect to the real database.

from fastapi import APIRouter, HTTPException, Query
from datetime import datetime
from typing import List, Optional

router = APIRouter()

# dummy DB
events = [
    {"name": "Purdue Homecoming", "date": "2025-10-25T18:00:00Z"},
    {"name": "Football vs. IU", "date": "2025-11-05T19:00:00Z"},
    {"name": "Friday Night with the Boys", "date": "2025-12-12T20:00:00Z"},
    {"name": "YoungBoy Concert in Chicago", "date": "2026-04-10T17:00:00Z"},
    {"name": "Workshop", "date": "2026-06-07T18:30:00Z"},
]

@router.get("/events")
def get_events(
    name: Optional[str] = Query(None, description="Search by event name"),
    startDate: Optional[str] = Query(None, description="Start date (ISO format)"),
    endDate: Optional[str] = Query(None, description="End date (ISO format)")
):
    """
    Returns a filtered list of events.
    - name → partial search
    - startDate/endDate → filter by date range
    """

    filtered_events = events

    # 1. filter by name
    if name:
        filtered_events = [
            e for e in filtered_events if name.lower() in e["name"].lower()
        ]

    # 2. filter by date range
    if startDate and endDate:
        try:
            # Parse dates from frontend (naive)
            start = datetime.fromisoformat(startDate.split(".")[0])
            end = datetime.fromisoformat(endDate.split(".")[0])
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid date format")

        filtered_events = [
            e
            for e in filtered_events
            if start <= datetime.fromisoformat(e["date"].replace("Z", "")) <= end
    ]

    return {"count": len(filtered_events), "events": filtered_events}
