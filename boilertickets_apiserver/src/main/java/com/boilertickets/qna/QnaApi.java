package com.boilertickets.qna;

import com.boilertickets.qna.api.model.QnaCreate;
import com.boilertickets.qna.api.model.Qna;
import com.boilertickets.qna.api.model.Answer;
import com.boilertickets.model.User;
import com.boilertickets.Util;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@RestController
public class QnaApi {

    Logger l = LoggerFactory.getLogger(QnaApi.class);
    private final QnaDB qnaDB;

    @Autowired
    public QnaApi(QnaDB qnaDB) {
        this.qnaDB = qnaDB;
    }

    /**
     * GET /{eventId}/qna
     * Fetch all Q&A (questions with answers) for a specific event
     */
    @GetMapping("/{eventId}/qna")
    public ResponseEntity<List<Qna>> eventIdQnaGet(@PathVariable("eventId") UUID eventId) {
        Optional<User> opUser = Util.getCurrentUser();
        l.info("In Get event qna");

        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdQnaGet");
            return ResponseEntity.status(501).build();
        }

        if (qnaDB == null) {
            l.error("QnaDB not available in eventIdQnaGet");
            return ResponseEntity.status(501).build();
        }

        try {
            List<Qna> questions = qnaDB.getAllQnaForEvent(eventId);
            
            if (questions == null || questions.isEmpty()) {
                return ResponseEntity.ok(List.of());
            }
            
            // Populate answers for each question
            for (Qna question : questions) {
                List<Answer> answers = qnaDB.getAnswersForQuestion(question.getQnaId());
                question.setAnswers(answers);
            }
            
            return ResponseEntity.ok(questions);
        } catch (Exception e) {
            l.error("Error fetching Q&A for event {}: {}", eventId, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * POST /{eventId}/qna
     * Publish a new question for an event
     */
    @PostMapping("/{eventId}/qna")
    public ResponseEntity<Qna> eventIdQnaPost(
            @PathVariable("eventId") UUID eventId,
            @RequestBody QnaCreate qnaCreate) {
                l.info("In post event qna");

        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdQnaPost");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        if (qnaDB == null) {
            l.error("QnaDB not available in eventIdQnaPost");
            return ResponseEntity.status(501).build();
        }

        try {
            // Validate input
            if (qnaCreate == null || qnaCreate.getContent() == null || qnaCreate.getContent().trim().isEmpty()) {
                l.warn("Empty question content for user {}", u.getUserId());
                return ResponseEntity.badRequest().build();
            }
            
            // Create question
            Qna created = qnaDB.addQuestion(eventId, u.getUserId(), qnaCreate.getContent());
            
            if (created == null) {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
            }
            
            return ResponseEntity.status(HttpStatus.CREATED).body(created);
        } catch (Exception e) {
            l.error("Error posting question for event {}: {}", eventId, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * GET /{eventId}/qna/{questionId}
     * Get a specific question with its answers
     */
    @GetMapping("/{eventId}/qna/{questionId}")
    public ResponseEntity<Qna> eventIdQnaQuestionIdGet(
            @PathVariable("eventId") UUID eventId,
            @PathVariable("questionId") UUID questionId) {
                l.info("In Get event qna questionid");

        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdQnaQuestionIdGet");
            return ResponseEntity.status(501).build();
        }

        if (qnaDB == null) {
            l.error("QnaDB not available in eventIdQnaQuestionIdGet");
            return ResponseEntity.status(501).build();
        }

        try {
            Qna q = qnaDB.getQuestionById(questionId);
            
            if (q == null) {
                return ResponseEntity.notFound().build();
            }
            
            // Verify question belongs to this event
            if (!q.getEventId().equals(eventId)) {
                return ResponseEntity.notFound().build();
            }
            
            // Attach answers
            List<Answer> answers = qnaDB.getAnswersForQuestion(questionId);
            q.setAnswers(answers);
            
            return ResponseEntity.ok(q);
        } catch (Exception e) {
            l.error("Error fetching question {} for event {}: {}", questionId, eventId, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * POST /{eventId}/qna/{questionId}
     * Submit an answer to a specific question
     */
    @PostMapping("/{eventId}/qna/{questionId}")
    public ResponseEntity<Answer> eventIdQnaQuestionIdPost(
            @PathVariable("eventId") UUID eventId,
            @PathVariable("questionId") UUID questionId,
            @RequestBody QnaCreate qnaCreate) {
                l.info("In Post event qna questionid ");

        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdQnaQuestionIdPost");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        if (qnaDB == null) {
            l.error("QnaDB not available in eventIdQnaQuestionIdPost");
            return ResponseEntity.status(501).build();
        }

        try {
            // Validate input
            if (qnaCreate == null || qnaCreate.getContent() == null || qnaCreate.getContent().trim().isEmpty()) {
                l.warn("Empty answer content for user {}", u.getUserId());
                return ResponseEntity.badRequest().build();
            }
            
            // Verify question exists and belongs to event
            Qna q = qnaDB.getQuestionById(questionId);
            if (q == null || !q.getEventId().equals(eventId)) {
                return ResponseEntity.notFound().build();
            }
            
            // Create answer
            Answer createdAnswer = qnaDB.addAnswer(questionId, u.getUserId(), qnaCreate.getContent());
            
            if (createdAnswer == null) {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
            }
            
            return ResponseEntity.status(HttpStatus.CREATED).body(createdAnswer);
        } catch (Exception e) {
            l.error("Error posting answer for question {}: {}", questionId, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * GET /{eventId}/qna/{questionId}/answers
     * Get all answers for a specific question
     */
    @GetMapping("/{eventId}/qna/{questionId}/answers")
    public ResponseEntity<List<Answer>> eventIdQnaQuestionIdAnswersGet(
            @PathVariable("eventId") UUID eventId,
            @PathVariable("questionId") UUID questionId) {
        l.info("In Get event qna questionid answers");
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdQnaQuestionIdAnswersGet");
            return ResponseEntity.status(501).build();
        }

        if (qnaDB == null) {
            l.error("QnaDB not available in eventIdQnaQuestionIdAnswersGet");
            return ResponseEntity.status(501).build();
        }

        try {
            Qna q = qnaDB.getQuestionById(questionId);
            
            if (q == null || !q.getEventId().equals(eventId)) {
                return ResponseEntity.notFound().build();
            }
            
            List<Answer> answers = qnaDB.getAnswersForQuestion(questionId);
            
            if (answers == null || answers.isEmpty()) {
                return ResponseEntity.ok(List.of());
            }
            
            return ResponseEntity.ok(answers);
        } catch (Exception e) {
            l.error("Error fetching answers for question {}: {}", questionId, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
}