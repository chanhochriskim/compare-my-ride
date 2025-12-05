package com.boilertickets.badges;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.UUID;

public class Badge {

    private UUID userId;
    private String badgeName;
    private OffsetDateTime createdAt;

    public Badge() {
    }

    public Badge(UUID userId, String badgeName, OffsetDateTime createdAt) {
        this.userId = userId;
        this.badgeName = badgeName;
        this.createdAt = createdAt;
    }

    public Badge(ResultSet rs) throws SQLException {
        this.userId = (UUID) rs.getObject("user_id");
        this.badgeName = rs.getString("badge_name");
        this.createdAt = rs.getObject("created_at", OffsetDateTime.class);
    }

    public UUID getUserId() {
        return userId;
    }

    public void setUserId(UUID userId) {
        this.userId = userId;
    }

    public String getBadgeName() {
        return badgeName;
    }

    public void setBadgeName(String badgeName) {
        this.badgeName = badgeName;
    }

    public OffsetDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(OffsetDateTime createdAt) {
        this.createdAt = createdAt;
    }
}
