# by the way, im using fastapi to create an api endpoint that fetches my friends from the database
# but hey, didnt we have to use java / springboot for this? (will confirm later) -- chris

from fastapi import APIRouter, HTTPException
from database import get_db_connection

router = APIRouter()

@router.get("/friends/{username}") # get friends of a user by username
def get_friends(username: str):
    conn = get_db_connection()
    cur = conn.cursor()

    cur.execute("""
        SELECT u.username
        FROM friendships f
        JOIN users u ON f.friend_id = u.user_id
        WHERE f.user_id = (
            SELECT user_id FROM users WHERE username = %s
        );
    """, (username,))

    friends = [row["username"] for row in cur.fetchall()]
    cur.close()
    conn.close()

    if not friends:
        raise HTTPException(status_code=404, detail="No friends found")

    return {"username": username, "friends": friends}
