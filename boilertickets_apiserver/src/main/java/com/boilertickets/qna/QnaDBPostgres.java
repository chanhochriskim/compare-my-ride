package com.boilertickets.qna;

import com.boilertickets.model.EventQna;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Repository
public class QnaDBPostgres extends QnaDB {

    private static final Logger l = LoggerFactory.getLogger(QnaDBPostgres.class);

    private static final String URL = "jdbc:postgresql://localhost:5432";
    private static final String DATABASE = System.getenv("PGDATABASE");
    private static final String USER = System.getenv("PGUSER");
    private static final String PASSWORD = System.getenv("PGPASSWORD");

    private static final String GET_QNA_FOR_EVENT =
            "SELECT q.*, u.username FROM event_qna q " +
            "JOIN users u ON q.user_id = u.user_id " +
            "WHERE q.event_id = ? AND q.is_deleted = FALSE " +
            "ORDER BY q.created_at ASC";

    private static final String INSERT_QUESTION =
            "INSERT INTO event_qna (event_id, user_id, content) VALUES (?, ?, ?) " +
            "RETURNING qna_id, event_id, user_id, parent_id, content, created_at, updated_at, is_deleted";

    private static final String INSERT_ANSWER =
            "INSERT INTO event_qna (event_id, user_id, parent_id, content) VALUES (?, ?, ?, ?) " +
            "RETURNING qna_id, event_id, user_id, parent_id, content, created_at, updated_at, is_deleted";


    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL + "/" + DATABASE, USER, PASSWORD);
    }

    @Override
    public List<EventQna> getQnaForEvent(UUID eventId) {
        List<EventQna> qnaList = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(GET_QNA_FOR_EVENT)) {
            stmt.setObject(1, eventId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    qnaList.add(new EventQna(rs));
                }
            }
        } catch (SQLException e) {
            l.error("Error fetching Q&A for event {}: {}", eventId, e.getMessage());
        }
        return qnaList;
    }

    @Override
    public EventQna addQuestion(UUID eventId, UUID userId, String content) {
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT_QUESTION)) {
            stmt.setObject(1, eventId);
            stmt.setObject(2, userId);
            stmt.setString(3, content);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new EventQna(rs);
                }
            }
        } catch (SQLException e) {
            l.error("Error adding question for event {}: {}", eventId, e.getMessage());
        }
        return null;
    }

    @Override
    public EventQna addAnswer(UUID eventId, UUID questionId, UUID userId, String content) {
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT_ANSWER)) {
            stmt.setObject(1, eventId);
            stmt.setObject(2, userId);
            stmt.setObject(3, questionId);
            stmt.setString(4, content);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new EventQna(rs);
                }
            }
        } catch (SQLException e) {
            l.error("Error adding answer for question {}: {}", questionId, e.getMessage());
        }
        return null;
    }
}
