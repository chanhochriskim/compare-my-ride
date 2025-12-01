from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from api.friends import router as friends_router
from api.events import router as events_router
from api.qna import router as qna_router


app = FastAPI()

# enable CORS to allow requests from your Flutter app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# router registering for friends endpoint (friends.py)
app.include_router(friends_router)
app.include_router(events_router)
app.include_router(qna_router)


@app.get("/")
def root():
    return {"message": "Backend is running!"}
