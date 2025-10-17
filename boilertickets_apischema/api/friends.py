# by the way, im using fastapi to create an api endpoint that fetches my friends from the database
# but hey, didnt we have to use java / springboot for this? (will confirm later) -- chris

from fastapi import APIRouter, HTTPException, Request
from pydantic import BaseModel

router = APIRouter()

class FriendRequestModel(BaseModel):
    from_user: str
    to_user: str

# Dummy "database"
users = ["chris", "ben", "minh", "thomas", "gabriel"]  # existing users
friendships = {
    "chris": ["ben", "minh", "thomas"],
    "ben": ["chris"],
    "minh": ["chris"],
    "thomas": ["chris"],
    "gabriel": [],
}
friend_requests = []  # store pending requests

@router.get("/friends/{username}")
def get_friends(username: str):
    if username.lower() not in users:
        raise HTTPException(status_code=404, detail="User not found")

    friends = friendships.get(username.lower(), [])
    return {"username": username, "friends": friends}

@router.post("/friends/request")
def send_friend_request(request_data: FriendRequestModel):
    from_user = request_data.from_user.lower()
    to_user = request_data.to_user.lower()

    # check if both users exist
    if from_user not in users or to_user not in users:
        raise HTTPException(status_code=404, detail="User not found")

    # Prevent sending to self
    if from_user == to_user:
        raise HTTPException(status_code=400, detail="Cannot send request to yourself")

    # Prevent sending to existing friend
    if to_user in friendships.get(from_user, []):
        raise HTTPException(status_code=400, detail="You are already friends")

    # Prevent sending duplicate requests
    if any(req for req in friend_requests if req["from_user"] == from_user and req["to_user"] == to_user):
        raise HTTPException(status_code=400, detail="Friend request already sent")

    # Store the new request
    friend_requests.append({"from_user": from_user, "to_user": to_user})
    print(f"**New friend request: {from_user} → {to_user}")

    return {"message": f"Friend request sent from {from_user} to {to_user}!"}

@router.get("/friends/pending/{username}")
def get_pending_requests(username: str):
    pending = [
        req["from_user"]
        for req in friend_requests
        if req["to_user"] == username.lower()
    ]
    return {"username": username, "pending_requests": pending}

@router.post("/friends/respond")
def respond_to_request(data: dict):
    from_user = data.get("from_user").lower()
    to_user = data.get("to_user").lower()
    accepted = data.get("accepted", False)

    # Remove from pending list
    global friend_requests
    friend_requests = [
        req for req in friend_requests
        if not (req["from_user"] == from_user and req["to_user"] == to_user)
    ]

    if accepted:
        # Add to both users' friend lists
        friendships[from_user].append(to_user)
        friendships[to_user].append(from_user)
        print(f"{to_user} accepted {from_user}'s request")
        return {"message": f"{to_user} accepted {from_user}'s request!"}
    else:
        print(f"{to_user} denied {from_user}'s request")
        return {"message": f"{to_user} denied {from_user}'s request."}

@router.post("/friends/remove")
def remove_friend(data: dict):
    user = data.get("user").lower()
    target = data.get("target").lower()

    # validate both users exist
    if user not in users or target not in users:
        raise HTTPException(status_code=404, detail="User not found")

    # remove from both friend lists if present
    if target in friendships.get(user, []):
        friendships[user].remove(target)
    if user in friendships.get(target, []):
        friendships[target].remove(user)

    print(f"{user} removed {target} from friends list")
    return {"message": f"{target} removed successfully from {user}'s friends"}
