package com.boilertickets.qna;

import java.util.List;
import java.util.UUID;

import com.boilertickets.qna.api.model.Qna;
import com.boilertickets.qna.api.model.Answer;

public interface QnaDB {
    /**
     * Retrieves all top-level questions and their associated answers for a given event.
     *
     * @param eventId The ID of the event.
     * @return A list of Qna objects, each representing a question and its answers (answers may be empty).
     */
    List<Qna> getAllQnaForEvent(UUID eventId);

    /**
     * Retrieves a specific question and its associated answers by its ID.
     *
     * @param questionId The ID of the question.
     * @return The Qna object representing the question and its answers, or null if not found.
     */
    Qna getQuestionById(UUID questionId);

    /**
     * Adds a new question to a specific event.
     *
     * @param eventId The ID of the event.
     * @param userId  The ID of the user asking the question.
     * @param content The content of the question.
     * @return The newly created Qna object representing the question (without answers initially).
     */
    Qna addQuestion(UUID eventId, UUID userId, String content);

    // -------------------------
    // Answer-related operations
    // -------------------------

    /**
     * Retrieves all answers for a given question (ordered oldest -> newest).
     *
     * @param questionId The ID of the question.
     * @return A list of Answer objects (empty list if none).
     */
    List<Answer> getAnswersForQuestion(UUID questionId);

    /**
     * Retrieves a single answer by its ID.
     *
     * @param answerId The ID of the answer (qna_id of the answer row).
     * @return The Answer object, or null if not found.
     */
    Answer getAnswerById(UUID answerId);

    /**
     * Adds an answer to an existing question.
     *
     * @param questionId The ID of the question to answer.
     * @param userId     The ID of the user providing the answer.
     * @param content    The content of the answer.
     * @return The newly created Answer object (not the parent question).
     */
    Answer addAnswer(UUID questionId, UUID userId, String content);
}
