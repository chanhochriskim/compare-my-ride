# QnA API endpoints
from fastapi import APIRouter, HTTPException
from typing import List
import uuid

router = APIRouter()

# Dummy database for Q&A
qna_db = []

@router.get("/events/{eventId}/qna", tags=["qna"])
def get_qna_for_event(eventId: str):
    # In a real app, you'd fetch this from a database
    return [q for q in qna_db if q["eventId"] == eventId]

@router.post("/events/{eventId}/qna", status_code=201, tags=["qna"])
def create_question(eventId: str, content: str):
    new_question = {
        "qnaId": str(uuid.uuid4()),
        "eventId": eventId,
        "userId": "user123",  # In a real app, this would come from auth
        "username": "testuser",
        "parentId": None,
        "content": content,
        "createdAt": "2025-11-30T12:00:00Z",
        "updatedAt": "2025-11-30T12:00:00Z",
        "isDeleted": False,
        "answers": []
    }
    qna_db.append(new_question)
    return new_question

@router.post("/events/{eventId}/qna/{questionId}", status_code=201, tags=["qna"])
def create_answer(eventId: str, questionId: str, content: str):
    # Find the parent question
    parent_question = next((q for q in qna_db if q["qnaId"] == questionId and q["eventId"] == eventId), None)
    if not parent_question:
        raise HTTPException(status_code=404, detail="Question not found")

    new_answer = {
        "qnaId": str(uuid.uuid4()),
        "eventId": eventId,
        "userId": "user456",  # In a real app, this would come from auth
        "username": "anotheruser",
        "parentId": questionId,
        "content": content,
        "createdAt": "2025-11-30T12:30:00Z",
        "updatedAt": "2025-11-30T12:30:00Z",
        "isDeleted": False,
        "answers": []
    }
    parent_question["answers"].append(new_answer)
    return new_answer
