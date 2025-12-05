package com.boilertickets.qna;

import com.boilertickets.qna.api.model.Qna;
import com.boilertickets.qna.api.model.Answer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import org.openapitools.jackson.nullable.JsonNullable;

import java.sql.*;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Repository
public class QnaDBPostgres implements QnaDB {
    private static final Logger l = LoggerFactory.getLogger(QnaDBPostgres.class);
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE") != null ? System.getenv("PGDATABASE") : "boilertickets";
    private static String password = System.getenv("PGPASSWORD") != null ? System.getenv("PGPASSWORD") : "";
    private static String user = System.getenv("PGUSER") != null ? System.getenv("PGUSER") : "postgres";

    private static Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    private Qna mapRowToQna(ResultSet rs) throws SQLException {
        Qna q = new Qna();
        q.setQnaId((UUID) rs.getObject("qna_id"));
        q.setEventId((UUID) rs.getObject("event_id"));
        q.setUserId((UUID) rs.getObject("user_id"));
        q.setUsername(rs.getString("username"));

        Object parentObj = rs.getObject("parent_id");
        if (parentObj == null) {
            q.setParentId(null);
        } else {
            q.setParentId((UUID) parentObj);
        }

        q.setContent(rs.getString("content"));
        q.setCreatedAt(rs.getObject("created_at", OffsetDateTime.class));
        q.setUpdatedAt(rs.getObject("updated_at", OffsetDateTime.class));
        q.setIsDeleted(rs.getBoolean("is_deleted"));
        return q;
    }

    // map an answer row to Answer
    private Answer mapRowToAnswer(ResultSet rs) throws SQLException {
        Answer a = new Answer();
        a.setQnaId((UUID) rs.getObject("qna_id"));

        // For Answer model parentId is usually a plain UUID (answers always have a parent),
        // so keep using UUID here. If your generated Answer uses JsonNullable as well,
        // change this the same way as for Qna above.
        a.setParentId((UUID) rs.getObject("parent_id"));

        a.setEventId((UUID) rs.getObject("event_id"));
        a.setUserId((UUID) rs.getObject("user_id"));
        a.setUsername(rs.getString("username"));
        a.setContent(rs.getString("content"));
        a.setCreatedAt(rs.getObject("created_at", OffsetDateTime.class));
        a.setUpdatedAt(rs.getObject("updated_at", OffsetDateTime.class));
        a.setIsDeleted(rs.getBoolean("is_deleted"));
        return a;
    }

    // get all questions for event (questions only), then attach answers via getAnswersForQuestion
    @Override
    public List<Qna> getAllQnaForEvent(UUID eventId) {
        List<Qna> questions = new ArrayList<>();
        String sql = """
            SELECT q.qna_id, q.event_id, q.user_id, u.username, q.parent_id, q.content, q.created_at, q.updated_at, q.is_deleted
            FROM event_qna q
            JOIN users u ON q.user_id = u.user_id
            WHERE q.event_id = ? AND q.parent_id IS NULL AND q.is_deleted = FALSE
            ORDER BY q.created_at ASC;
            """;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setObject(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Qna q = mapRowToQna(rs);
                    // attach answers (N+1 approach) — simple and easy
                    List<Answer> answers = getAnswersForQuestion(q.getQnaId());
                    q.setAnswers(answers);
                    questions.add(q);
                }
            }
        } catch (SQLException e) {
            l.error("Error fetching questions for event {}: {}", eventId, e.getMessage(), e);
        }
        return questions;
    }

    @Override
    public Qna getQuestionById(UUID questionId) {
        String sql = """
            SELECT q.qna_id, q.event_id, q.user_id, u.username, q.parent_id, q.content, q.created_at, q.updated_at, q.is_deleted
            FROM event_qna q
            JOIN users u ON q.user_id = u.user_id
            WHERE q.qna_id = ? AND q.parent_id IS NULL AND q.is_deleted = FALSE;
            """;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setObject(1, questionId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Qna q = mapRowToQna(rs);
                    q.setAnswers(getAnswersForQuestion(questionId));
                    return q;
                }
            }
        } catch (SQLException e) {
            l.error("Error fetching question {}: {}", questionId, e.getMessage(), e);
        }
        return null;
    }

    @Override
    public Qna addQuestion(UUID eventId, UUID userId, String content) {
        String insert = """
            INSERT INTO event_qna (event_id, user_id, content, parent_id)
            VALUES (?, ?, ?, NULL)
            RETURNING qna_id;
            """;
        UUID id = null;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(insert)) {
            ps.setObject(1, eventId);
            ps.setObject(2, userId);
            ps.setString(3, content);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    id = (UUID) rs.getObject("qna_id");
                }
            }
        } catch (SQLException e) {
            l.error("Error inserting question: {}", e.getMessage(), e);
            return null;
        }
        if (id != null) return getQuestionById(id);
        return null;
    }

    @Override
    public List<Answer> getAnswersForQuestion(UUID questionId) {
        List<Answer> answers = new ArrayList<>();
        String sql = """
            SELECT ea.qna_id, ea.parent_id, ea.event_id, ea.user_id, u.username, ea.content, ea.created_at, ea.updated_at, ea.is_deleted
            FROM event_qna ea
            JOIN users u ON ea.user_id = u.user_id
            WHERE ea.parent_id = ? AND ea.is_deleted = FALSE
            ORDER BY ea.created_at ASC;
            """;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setObject(1, questionId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    answers.add(mapRowToAnswer(rs));
                }
            }
        } catch (SQLException e) {
            l.error("Error fetching answers for question {}: {}", questionId, e.getMessage(), e);
        }
        return answers;
    }

    @Override
    public Answer getAnswerById(UUID answerId) {
        String sql = """
            SELECT ea.qna_id, ea.parent_id, ea.event_id, ea.user_id, u.username, ea.content, ea.created_at, ea.updated_at, ea.is_deleted
            FROM event_qna ea
            JOIN users u ON ea.user_id = u.user_id
            WHERE ea.qna_id = ? AND ea.parent_id IS NOT NULL AND ea.is_deleted = FALSE;
            """;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setObject(1, answerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRowToAnswer(rs);
            }
        } catch (SQLException e) {
            l.error("Error fetching answer {}: {}", answerId, e.getMessage(), e);
        }
        return null;
    }

    @Override
    public Answer addAnswer(UUID questionId, UUID userId, String content) {
        // Ensure question exists and get its eventId
        Qna question = getQuestionById(questionId);
        if (question == null) {
            l.warn("Question {} not found", questionId);
            return null;
        }
        String insert = """
            INSERT INTO event_qna (event_id, user_id, content, parent_id)
            VALUES (?, ?, ?, ?)
            RETURNING qna_id;
            """;
        UUID newId = null;
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(insert)) {
            ps.setObject(1, question.getEventId());
            ps.setObject(2, userId);
            ps.setString(3, content);
            ps.setObject(4, questionId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) newId = (UUID) rs.getObject("qna_id");
            }
        } catch (SQLException e) {
            l.error("Error inserting answer for question {}: {}", questionId, e.getMessage(), e);
            return null;
        }
        if (newId != null) return getAnswerById(newId);
        return null;
    }
}
