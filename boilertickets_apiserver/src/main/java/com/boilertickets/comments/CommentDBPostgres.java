package com.boilertickets.comments;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.boilertickets.model.Comment;

/**
 * Postgres implementation of CommentDB using plain JDBC.
 */
@Repository
public class CommentDBPostgres extends CommentDB {

    private static final Logger l = LoggerFactory.getLogger(CommentDBPostgres.class);

    // These match the style from EventDBPostgres
    private static final String URL      = "jdbc:postgresql://localhost:5432";
    private static final String DATABASE = System.getenv("PGDATABASE");
    private static final String USER     = System.getenv("PGUSER");
    private static final String PASSWORD = System.getenv("PGPASSWORD");

    // ----- SQL queries -----
    private static final String GET_COMMENTS_FOR_EVENT =
            "SELECT c.comment_id, c.event_id, c.user_id, c.content, " +
            "       c.created_at, c.updated_at, c.is_deleted, u.username " +
            "FROM comments c " +
            "JOIN users u ON c.user_id = u.user_id " +
            "WHERE c.event_id = ? " +
            "  AND c.is_deleted = FALSE " +
            "ORDER BY c.created_at ASC";

    private static final String INSERT_COMMENT =
            "INSERT INTO comments (event_id, user_id, content) " +
            "VALUES (?, ?, ?) " +
            "RETURNING comment_id, event_id, user_id, content, " +
            "          created_at, updated_at, is_deleted";

    private static final String SOFT_DELETE_COMMENT =
            "UPDATE comments " +
            "SET is_deleted = TRUE, updated_at = NOW() " +
            "WHERE comment_id = ? AND user_id = ? AND is_deleted = FALSE";


    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL + "/" + DATABASE, USER, PASSWORD);
    }

    // ----- Implement CommentDB methods -----
    @Override
    public List<Comment> getCommentsForEvent(UUID eventId) {
        List<Comment> comments = new ArrayList<>();

        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(GET_COMMENTS_FOR_EVENT)) {

            stmt.setObject(1, eventId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    comments.add(new Comment(rs));
                }
            }
        } catch (SQLException e) {
            l.error("Error fetching comments for event {}\n{}", eventId, e.getMessage());
        }

        return comments;
    }

    @Override
    public Comment addComment(UUID eventId, UUID userId, String content) {
        // Basic guard; you can add more validation later if needed
        if (content == null || content.trim().isEmpty()) {
            l.warn("Attempted to add empty comment for event {}", eventId);
            return null;
        }

        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT_COMMENT)) {

            stmt.setObject(1, eventId);
            stmt.setObject(2, userId);
            stmt.setString(3, content.trim());

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    // NOTE: this ResultSet does not include username; that's fine
                    // for now since the API can refetch or you can extend the RETURNING
                    return new Comment(rs);
                }
            }
        } catch (SQLException e) {
            l.error("Error adding comment for event {} and user {}\n{}", eventId, userId, e.getMessage());
        }

        return null;
    }

    @Override
    public boolean softDeleteComment(UUID commentId, UUID userId) {
        int rowsUpdated = 0;

        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(SOFT_DELETE_COMMENT)) {

            stmt.setObject(1, commentId);
            stmt.setObject(2, userId);

            rowsUpdated = stmt.executeUpdate();
        } catch (SQLException e) {
            l.error("Error soft-deleting comment {} by user {}\n{}", commentId, userId, e.getMessage());
        }

        return rowsUpdated > 0;
    }
}
