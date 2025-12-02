package com.boilertickets.model;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.UUID;

public class EventQna {

    private UUID qnaId;
    private UUID eventId;
    private UUID userId;
    private String username; // For joins
    private UUID parentId;
    private String content;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;
    private boolean isDeleted;

    public EventQna() {}

    public EventQna(ResultSet rs) throws SQLException {
        this.qnaId = (UUID) rs.getObject("qna_id");
        this.eventId = (UUID) rs.getObject("event_id");
        this.userId = (UUID) rs.getObject("user_id");
        this.parentId = (UUID) rs.getObject("parent_id");
        this.content = rs.getString("content");
        this.createdAt = rs.getObject("created_at", OffsetDateTime.class);
        this.updatedAt = rs.getObject("updated_at", OffsetDateTime.class);
        this.isDeleted = rs.getBoolean("is_deleted");

        try {
            this.username = rs.getString("username");
        } catch (SQLException ignored) {
            this.username = null;
        }
    }

    // Getters and Setters
    public UUID getQnaId() {
        return qnaId;
    }

    public void setQnaId(UUID qnaId) {
        this.qnaId = qnaId;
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

    public UUID getParentId() {
        return parentId;
    }

    public void setParentId(UUID parentId) {
        this.parentId = parentId;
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

    public void setDeleted(boolean isDeleted) {
        this.isDeleted = isDeleted;
    }
}
