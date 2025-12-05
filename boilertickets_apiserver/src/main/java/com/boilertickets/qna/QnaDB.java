package com.boilertickets.qna;

import java.util.List;
import java.util.UUID;
import com.boilertickets.qna.api.model.Qna;
public interface QnaDB {
    /**
     * Retrieves all top-level questions and their associated answers for a given event.
     *
     * @param eventId The ID of the event.
     * @return A list of Qna objects, each representing a question and its answer.
     */
    List<Qna> getAllQnaForEvent(UUID eventId);

    /**
     * Retrieves a specific question and its associated answer by its ID.
     *
     * @param questionId The ID of the question.
     * @return The Qna object representing the question and its answer, or null if not found.
     */
    Qna getQuestionById(UUID questionId);

    /**
     * Adds a new question to a specific event.
     *
     * @param eventId The ID of the event.
     * @param userId  The ID of the user asking the question.
     * @param content The content of the question.
     * @return The newly created Qna object representing the question (without an answer initially).
     */
    Qna addQuestion(UUID eventId, UUID userId, String content);

    /**
     * Adds an answer to an existing question.
     *
     * @param questionId The ID of the question to answer.
     * @param userId     The ID of the user providing the answer.
     * @param content    The content of the answer.
     * @return The updated Qna object representing the question with its new answer.
     */
    Qna addAnswer(UUID questionId, UUID userId, String content);
}