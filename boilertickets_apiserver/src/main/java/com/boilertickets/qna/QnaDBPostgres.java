package com.boilertickets.qna;

// Removed import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

// Removed import com.boilertickets.events.EventDBPostgres;
// Removed import javax.sql.DataSource;

import java.sql.Connection; // Keep this import
import java.sql.DriverManager; // New import
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import com.boilertickets.qna.api.model.Qna;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public class QnaDBPostgres implements QnaDB {

    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");

    // Default no-argument constructor for Spring to create an instance
    public QnaDBPostgres() {
        // No DataSource to inject, so nothing to do here
    }

    private Qna mapRowToQna(ResultSet rs) throws SQLException {
        UUID qnaId = (UUID) rs.getObject("qna_id");
        UUID eventId = (UUID) rs.getObject("event_id");
        UUID userId = (UUID) rs.getObject("user_id");
        String username = rs.getString("username"); // From join with users table
        String content = rs.getString("content");
        OffsetDateTime createdAt = rs.getObject("created_at", OffsetDateTime.class);
        OffsetDateTime updatedAt = rs.getObject("updated_at", OffsetDateTime.class);
        Boolean isDeleted = rs.getBoolean("is_deleted");

        //            (qnaId, eventId, userId, username, content, null, createdAt, updatedAt, isDeleted);
        return new Qna()
            .qnaId(qnaId)
            .eventId(eventId)
            .userId(userId)
            .username(username)
            .content(content)
            .createdAt(createdAt)
            .updatedAt(updatedAt)
            .isDeleted(isDeleted);
    }

    private Qna mapRowToQnaWithAnswer(ResultSet rs) throws SQLException {
        UUID qnaId = (UUID) rs.getObject("qna_id");
        UUID eventId = (UUID) rs.getObject("event_id");
        UUID userId = (UUID) rs.getObject("user_id");
        String username = rs.getString("username"); // From join with users table
        String content = rs.getString("content");
        OffsetDateTime createdAt = rs.getObject("created_at", OffsetDateTime.class);
        OffsetDateTime updatedAt = rs.getObject("updated_at", OffsetDateTime.class);
        Boolean isDeleted = rs.getBoolean("is_deleted");

        String answerContent = rs.getString("answer_content"); // Alias from query

        Qna qna = new Qna()
                .qnaId(qnaId)
                .eventId(eventId)
                .userId(userId)
                .username(username)
                .content(content)
                .createdAt(createdAt)
                .updatedAt(updatedAt)
                .isDeleted(isDeleted);
//            new Qna(qnaId, eventId, userId, username, content, answerContent, createdAt, updatedAt, isDeleted);
        return qna;
    }


    @Override
    public List<Qna> getAllQnaForEvent(UUID eventId) {
        List<Qna> qnaList = new ArrayList<>();
        String sql = """
                SELECT
                    q.qna_id,
                    q.event_id,
                    q.user_id,
                    u.username,
                    q.content,
                    q.created_at,
                    q.updated_at,
                    q.is_deleted,
                    a.content AS answer_content
                FROM event_qna q
                JOIN users u ON q.user_id = u.user_id
                LEFT JOIN event_qna a ON q.qna_id = a.parent_id
                WHERE q.event_id = ? AND q.parent_id IS NULL AND q.is_deleted = FALSE
                ORDER BY q.created_at;
                """;
        try (Connection conn = DriverManager.getConnection(url + database, user, password); // Use DriverManager
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setObject(1, eventId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    qnaList.add(mapRowToQnaWithAnswer(rs));
                }
            }
        } catch (SQLException e) {
            // Log the exception (e.g., using SLF4J)
            System.err.println("Error fetching all Q&A for event " + eventId + ": " + e.getMessage());
            // Depending on policy, rethrow as a custom runtime exception or return empty list
        }
        return qnaList;
    }

    @Override
    public Qna getQuestionById(UUID questionId) {
        String sql = """
                SELECT
                    q.qna_id,
                    q.event_id,
                    q.user_id,
                    u.username,
                    q.content,
                    q.created_at,
                    q.updated_at,
                    q.is_deleted,
                    a.content AS answer_content
                FROM event_qna q
                JOIN users u ON q.user_id = u.user_id
                LEFT JOIN event_qna a ON q.qna_id = a.parent_id
                WHERE q.qna_id = ? AND q.parent_id IS NULL AND q.is_deleted = FALSE;
                """;
        try (Connection conn = DriverManager.getConnection(url + database, user, password); // Use DriverManager
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setObject(1, questionId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRowToQnaWithAnswer(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error fetching question by ID " + questionId + ": " + e.getMessage());
        }
        return null;
    }

    @Override
    public Qna addQuestion(UUID eventId, UUID userId, String content) {
        String insertSql = """
                INSERT INTO event_qna (event_id, user_id, content, parent_id)
                VALUES (?, ?, ?, NULL)
                RETURNING qna_id, created_at, updated_at;
                """;
        UUID newQnaId = null;
        LocalDateTime createdAt = null;
        LocalDateTime updatedAt = null;

        try (Connection conn = DriverManager.getConnection(url + database, user, password); // Use DriverManager
             PreparedStatement stmt = conn.prepareStatement(insertSql)) {
            stmt.setObject(1, eventId);
            stmt.setObject(2, userId);
            stmt.setString(3, content);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    newQnaId = (UUID) rs.getObject("qna_id");
                    createdAt = rs.getTimestamp("created_at").toLocalDateTime();
                    updatedAt = rs.getTimestamp("updated_at").toLocalDateTime();
                }
            }
        } catch (SQLException e) {
            System.err.println("Error adding question for event " + eventId + " by user " + userId + ": " + e.getMessage());
            return null;
        }

        if (newQnaId != null) {
            // Retrieve the full Qna object, including username
            return getQuestionById(newQnaId);
        }
        return null;
    }

    @Override
    public Qna addAnswer(UUID questionId, UUID userId, String content) {
        // First, check if the question exists and doesn't already have an answer
        Optional<Qna> existingQuestion = Optional.ofNullable(getQuestionById(questionId));
        if (existingQuestion.isEmpty() || existingQuestion.get().getAnswerContent() != null) {
            System.err.println("Question " + questionId + " not found or already has an answer.");
            return null; // Question not found or already answered
        }

        String insertAnswerSql = """
                INSERT INTO event_qna (event_id, user_id, content, parent_id)
                VALUES (?, ?, ?, ?)
                RETURNING qna_id, created_at, updated_at;
                """;

        UUID newAnswerId = null;
        LocalDateTime createdAt = null;
        LocalDateTime updatedAt = null;

        try (Connection conn = DriverManager.getConnection(url + database, user, password); // Use DriverManager
             PreparedStatement stmt = conn.prepareStatement(insertAnswerSql)) {
            stmt.setObject(1, existingQuestion.get().getEventId()); // Get eventId from the question
            stmt.setObject(2, userId);
            stmt.setString(3, content);
            stmt.setObject(4, questionId); // Link to the question as parent_id
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    newAnswerId = (UUID) rs.getObject("qna_id");
                    createdAt = rs.getTimestamp("created_at").toLocalDateTime();
                    updatedAt = rs.getTimestamp("updated_at").toLocalDateTime();
                }
            }
        } catch (SQLException e) {
            System.err.println("Error adding answer to question " + questionId + " by user " + userId + ": " + e.getMessage());
            return null;
        }

        // After adding the answer, retrieve the updated question with its new answer
        if (newAnswerId != null) {
            return getQuestionById(questionId);
        }
        return null;
    }
}