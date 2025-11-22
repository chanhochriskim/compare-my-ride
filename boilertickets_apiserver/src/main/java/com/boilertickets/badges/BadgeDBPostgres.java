package com.boilertickets.badges;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.Logger;
import org.springframework.stereotype.Repository;

@Repository
public class BadgeDBPostgres extends BadgeDB {

    Logger l = org.slf4j.LoggerFactory.getLogger(BadgeDBPostgres.class);
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");

    private static final String ADD_BADGE = "INSERT INTO user_badges (user_id, badge_name) VALUES (?, ?);";
    private static final String GET_BADGES_BY_USER_ID = "SELECT * FROM user_badges WHERE user_id = ?;";

    private static BadgeDBPostgres instance = null;

    public static Optional<BadgeDB> getInstance() {
        if (instance == null) {
            instance = new BadgeDBPostgres();
        }
        return Optional.of(instance);
    }

    private static Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    @Override
    public void addBadge(Badge badge) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(ADD_BADGE)) {
            pstmt.setObject(1, badge.getUserId());
            pstmt.setString(2, badge.getBadgeName());
            pstmt.executeUpdate();
        } catch (SQLException e) {
            l.error("Error adding badge", e.getMessage());
        }
    }

    @Override
    public List<Badge> getBadgesByUserId(UUID userId) {
        List<Badge> badges = new ArrayList<>();
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(GET_BADGES_BY_USER_ID)) {
            pstmt.setObject(1, userId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                badges.add(new Badge(rs));
            }
        } catch (SQLException e) {
            l.error("Error getting badges by user id", e.getMessage());
        }
        return badges;
    }
}
