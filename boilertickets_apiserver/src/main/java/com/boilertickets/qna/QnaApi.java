package com.boilertickets.qna;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/events/{eventId}/qna")
public class QnaApi {

    private final QnaDB qnaDB;

    @Autowired
    public QnaApi(QnaDB qnaDB) {
        this.qnaDB = qnaDB;
    }

    /**
     * Get all questions and answers for an event.
     * Corresponds to GET /events/{eventId}/qna
     * @param eventId The ID of the event.
     * @return A list of Qna objects.
     */
    @GetMapping
    public ResponseEntity<List<Qna>> getAllQnaForEvent(@PathVariable("eventId") UUID eventId) {
        List<Qna> qnaList = qnaDB.getAllQnaForEvent(eventId);
        if (qnaList.isEmpty()) {
            return new ResponseEntity<>(HttpStatus.NO_CONTENT);
        }
        return new ResponseEntity<>(qnaList, HttpStatus.OK);
    }

    /**
     * Get a specific question or answer by questionId.
     * Corresponds to GET /events/{eventId}/qna/{questionId}
     * @param eventId Not directly used but required by path.
     * @param questionId The ID of the question.
     * @return The Qna object for the specific question.
     */
    @GetMapping("/{questionId}")
    public ResponseEntity<Qna> getQuestionById(@PathVariable("eventId") UUID eventId, @PathVariable("questionId") UUID questionId) {
        Qna qna = qnaDB.getQuestionById(questionId);
        if (qna == null) {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        }
        return new ResponseEntity<>(qna, HttpStatus.OK);
    }

    /**
     * Post a new question for an event.
     * Corresponds to POST /events/{eventId}/qna
     * @param eventId The ID of the event.
     * @param qnaCreateRequest The request body containing the content of the question.
     * @return The newly created Qna object.
     */
    @PostMapping
    public ResponseEntity<Qna> addQuestion(@PathVariable("eventId") UUID eventId, @RequestBody QnaCreateRequest qnaCreateRequest) {
        // TODO: Replace with actual authenticated user ID
        UUID currentUserId = UUID.fromString("00000000-0000-0000-0000-000000000001"); // Placeholder user ID

        Qna newQuestion = qnaDB.addQuestion(eventId, currentUserId, qnaCreateRequest.getContent());
        if (newQuestion == null) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
        return new ResponseEntity<>(newQuestion, HttpStatus.CREATED);
    }

    /**
     * Post an answer to a specific question.
     * Corresponds to POST /events/{eventId}/qna/{questionId}
     * @param eventId Not directly used but required by path.
     * @param questionId The ID of the question to answer.
     * @param qnaCreateRequest The request body containing the content of the answer.
     * @return The updated Qna object with the new answer.
     */
    @PostMapping("/{questionId}")
    public ResponseEntity<Qna> addAnswer(@PathVariable("eventId") UUID eventId, @PathVariable("questionId") UUID questionId, @RequestBody QnaCreateRequest qnaCreateRequest) {
        // TODO: Replace with actual authenticated user ID
        UUID currentUserId = UUID.fromString("00000000-0000-0000-0000-000000000001"); // Placeholder user ID

        Qna updatedQna = qnaDB.addAnswer(questionId, currentUserId, qnaCreateRequest.getContent());
        if (updatedQna == null) {
            // This could mean question not found, or question already has an answer
            return new ResponseEntity<>(HttpStatus.BAD_REQUEST);
        }
        return new ResponseEntity<>(updatedQna, HttpStatus.CREATED);
    }
}