package com.boilertickets.qna;

import com.boilertickets.qna.api.model.QnaCreate;
import com.boilertickets.qna.api.model.Qna;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import com.boilertickets.qna.api.EventIdApi;
import java.util.List;
import java.util.UUID;

/**
 * Two classes cannot hold overlapping mappings, you can have child classes inherit the parents' path,
 * but this is just easier
 */
@RestController
@RequestMapping("/qna/")
public class QnaApi implements EventIdApi{

    private final QnaDB qnaDB;

    @Autowired
    public QnaApi(QnaDB qnaDB) {
        this.qnaDB = qnaDB;
    }


    /**
     * GET /{eventId}/qna : Get all questions and answers for an event
     *
     * @param eventId (required)
     * @return A list of questions and answers (status code 200)
     */
    @Override
    public ResponseEntity<List<Qna>> eventIdQnaGet(UUID eventId) {
        List<Qna> qnaList = qnaDB.getAllQnaForEvent(eventId);
        if (qnaList.isEmpty()) {
            return new ResponseEntity<>(HttpStatus.NO_CONTENT);
        }
        return ResponseEntity.ok(qnaList);
    }

    /**
     * POST /{eventId}/qna : Post a new question for an event
     *
     * @param eventId   (required)
     * @param qnaCreate (required)
     * @return Question created successfully (status code 201)
     */
    @Override
    public ResponseEntity<com.boilertickets.qna.api.model.Qna> eventIdQnaPost(UUID eventId, QnaCreate qnaCreate) {
        UUID currentUserId = UUID.fromString("00000000-0000-0000-0000-000000000001"); // Placeholder user ID

        Qna newQuestion = qnaDB.addQuestion(eventId, currentUserId, qnaCreate.getContent());
        if (newQuestion == null) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
        return new ResponseEntity<>(newQuestion, HttpStatus.CREATED);    }

    /**
     * GET /{eventId}/qna/{questionId} : Get a specific question or answer
     *
     * @param eventId    (required)
     * @param questionId (required)
     * @return A specific question or answer (status code 200)
     * or Question or answer not found (status code 404)
     */
    @Override
    public ResponseEntity<com.boilertickets.qna.api.model.Qna> eventIdQnaQuestionIdGet(UUID eventId, UUID questionId) {
        Qna qna = qnaDB.getQuestionById(questionId);
        if (qna == null) {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        }
        return new ResponseEntity<>(qna, HttpStatus.OK);    }

    /**
     * POST /{eventId}/qna/{questionId} : Post an answer to a specific question
     *
     * @param eventId    (required)
     * @param questionId (required)
     * @param qnaCreate  (required)
     * @return Answer created successfully (status code 201)
     */
    @Override
    public ResponseEntity<com.boilertickets.qna.api.model.Qna> eventIdQnaQuestionIdPost(UUID eventId, UUID questionId, QnaCreate qnaCreate) {
// TODO: Replace with actual authenticated user ID
        UUID currentUserId = UUID.fromString("00000000-0000-0000-0000-000000000001"); // Placeholder user ID

        Qna newQuestion = qnaDB.addQuestion(eventId, currentUserId, qnaCreate.getContent());
        if (newQuestion == null) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
        return new ResponseEntity<>(newQuestion, HttpStatus.CREATED);    }
}