package com.boilertickets.qna;

import java.time.LocalDateTime;
import java.util.UUID;

public class Qna {
    private UUID qnaId;
    private UUID eventId;
    private UUID userId;
    private String username;
    private String content; // Question content
    private String answerContent; // Answer content (nullable)
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private Boolean isDeleted;

    public Qna() {
    }

    public Qna(UUID qnaId, UUID eventId, UUID userId, String username, String content, String answerContent, LocalDateTime createdAt, LocalDateTime updatedAt, Boolean isDeleted) {
        this.qnaId = qnaId;
        this.eventId = eventId;
        this.userId = userId;
        this.username = username;
        this.content = content;
        this.answerContent = answerContent;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
        this.isDeleted = isDeleted;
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

    public void voidSetUserId(UUID userId) {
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

    public String getAnswerContent() {
        return answerContent;
    }

    public void setAnswerContent(String answerContent) {
        this.answerContent = answerContent;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public Boolean getIsDeleted() {
        return isDeleted;
    }

    public void setIsDeleted(Boolean deleted) {
        isDeleted = deleted;
    }
}
