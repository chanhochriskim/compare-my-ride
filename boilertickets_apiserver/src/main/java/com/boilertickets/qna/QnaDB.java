package com.boilertickets.qna;

import com.boilertickets.model.EventQna;
import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Repository;

@Repository
public abstract class QnaDB {
    public abstract List<EventQna> getQnaForEvent(UUID eventId);
    public abstract EventQna addQuestion(UUID eventId, UUID userId, String content);
    public abstract EventQna addAnswer(UUID eventId, UUID questionId, UUID userId, String content);
}
