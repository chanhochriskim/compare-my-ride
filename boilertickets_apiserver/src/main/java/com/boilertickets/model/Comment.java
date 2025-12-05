package com.boilertickets.model;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.UUID;

/**
 * Represents a comment left by a user on an event.
 *
 * DB mapping:
 *  - comments.comment_id   -> commentId
 *  - comments.event_id     -> eventId
 *  - comments.user_id      -> userId
 *  - comments.content      -> content
 *  - comments.created_at   -> createdAt
 *  - comments.updated_at   -> updatedAt
 *  - comments.is_deleted   -> isDeleted
 *
 *  When joined with users:
 *  - users.username        -> username
 */
public class Comment {

    private UUID commentId;
    private UUID eventId;
    private UUID userId;
    private String username;        // populated when we JOIN with users 
    private String content;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;
    private boolean isDeleted;

    public Comment() {
        // default constructor
    }

    public Comment(UUID commentId,
                   UUID eventId,
                   UUID userId,
                   String username,
                   String content,
                   OffsetDateTime createdAt,
                   OffsetDateTime updatedAt,
                   boolean isDeleted) {
        this.commentId = commentId;
        this.eventId = eventId;
        this.userId = userId;
        this.username = username;
        this.content = content;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
        this.isDeleted = isDeleted;
    }

    /**
     * Convenience constructor for mapping directly from a ResultSet.
     * Expects columns:
     *   comment_id, event_id, user_id, content, created_at, updated_at, is_deleted
     * and optionally "username" if joined with users.
     */
    public Comment(ResultSet rs) throws SQLException {
        this.commentId = (UUID) rs.getObject("comment_id");
        this.eventId = (UUID) rs.getObject("event_id");
        this.userId = (UUID) rs.getObject("user_id");
        this.content = rs.getString("content");

        // Map timestamps; handle possible nulls defensively
        java.sql.Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            this.createdAt = createdTs.toInstant().atOffset(ZoneOffset.UTC);
        }

        java.sql.Timestamp updatedTs = null;
        try {
            updatedTs = rs.getTimestamp("updated_at");
        } catch (SQLException ignored) {
            // some queries might not select updated_at; safe to ignore
        }
        if (updatedTs != null) {
            this.updatedAt = updatedTs.toInstant().atOffset(ZoneOffset.UTC);
        }

        boolean deleted = false;
        try {
            deleted = rs.getBoolean("is_deleted");
        } catch (SQLException ignored) {
            // if column not selected, leave default false
        }
        this.isDeleted = deleted;

        // username is optional (only when JOINing with users)
        try {
            this.username = rs.getString("username");
        } catch (SQLException ignored) {
            this.username = null;
        }
    }

    // ---------- Getters & Setters ----------

    public UUID getCommentId() {
        return commentId;
    }

    public void setCommentId(UUID commentId) {
        this.commentId = commentId;
    }

    public UUID getEventId() {
        return eventId;
    }

    public void setEventId(UUID eventId) {
        this.eventId = eventId;
    }

    public UUID getUserId() {
        return userId;
    }

    public void setUserId(UUID userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public OffsetDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(OffsetDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public OffsetDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(OffsetDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public boolean isDeleted() {
        return isDeleted;
    }

    public void setDeleted(boolean deleted) {
        isDeleted = deleted;
    }

}
