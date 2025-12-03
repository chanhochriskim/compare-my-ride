package com.boilertickets.qna;

import com.boilertickets.Util;
import com.boilertickets.model.EventQna;
import com.boilertickets.model.User;
import com.boilertickets.qna.api.model.Qna;
import com.boilertickets.qna.api.model.QnaCreate;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/events")
public class QnaApi {

    private final QnaDB qnaDB;

    @Autowired
    public QnaApi(QnaDB qnaDB) {
        this.qnaDB = qnaDB;
    }

    private Qna toQnaDto(EventQna eventQna) {
        if (eventQna == null) {
            return null;
        }
        Qna qna = new Qna();
        qna.setQnaId(eventQna.getQnaId());
        qna.setEventId(eventQna.getEventId());
        qna.setUserId(eventQna.getUserId());
        qna.setUsername(eventQna.getUsername());
        //qna.setParentId(eventQna.getParentId());
        qna.setContent(eventQna.getContent());
        qna.setCreatedAt(eventQna.getCreatedAt());
        qna.setUpdatedAt(eventQna.getUpdatedAt());
        qna.setIsDeleted(eventQna.isDeleted());
        return qna;
    }

    @GetMapping("/{eventId}/qna")
    public ResponseEntity<List<Qna>> getQnaForEvent(@PathVariable UUID eventId) {
        List<EventQna> qnaForEvent = qnaDB.getQnaForEvent(eventId);
        List<Qna> qnaDtos = qnaForEvent.stream().map(this::toQnaDto).collect(Collectors.toList());
        return ResponseEntity.ok(qnaDtos);
    }

    @PostMapping("/{eventId}/qna")
    public ResponseEntity<Qna> addQuestion(@PathVariable UUID eventId, @RequestBody QnaCreate qnaCreate) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            return ResponseEntity.status(401).build();
        }
        User user = opUser.get();
        EventQna addedQuestion = qnaDB.addQuestion(eventId, user.getUserId(), qnaCreate.getContent());
        if (addedQuestion == null) {
            return ResponseEntity.status(500).build();
        }
        return ResponseEntity.status(201).body(toQnaDto(addedQuestion));
    }

    @PostMapping("/{eventId}/qna/{questionId}")
    public ResponseEntity<Qna> addAnswer(@PathVariable UUID eventId, @PathVariable UUID questionId, @RequestBody QnaCreate qnaCreate) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            return ResponseEntity.status(401).build();
        }
        User user = opUser.get();
        EventQna addedAnswer = qnaDB.addAnswer(eventId, questionId, user.getUserId(), qnaCreate.getContent());
        if (addedAnswer == null) {
            return ResponseEntity.status(500).build();
        }
        return ResponseEntity.status(201).body(toQnaDto(addedAnswer));
    }
}
