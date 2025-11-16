package com.boilertickets.history;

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
public class HistoryDBPostgres extends HistoryDB {

    Logger l = org.slf4j.LoggerFactory.getLogger(HistoryDBPostgres.class);
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");

    private static final String GET_FRIENDS_ATTENDED_EVENTS = "SELECT DISTINCT CAST(ae.event_id AS VARCHAR) FROM attended_events ae JOIN friendships f ON ae.user_id = f.friend_id WHERE f.user_id = ?";

    private static HistoryDBPostgres instance = null;

    public static Optional<HistoryDB> getInstance() {
        if (instance == null) {
            instance = new HistoryDBPostgres();
        }
        return Optional.of(instance);
    }

    private static Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    @Override
    public List<String> getFriendsAttendedEvents(UUID userId) {
        List<String> eventIds = new ArrayList<>();
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(GET_FRIENDS_ATTENDED_EVENTS)) {

            pstmt.setObject(1, userId);

            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                eventIds.add(results.getString("event_id"));
            }

        } catch (SQLException e) {
            l.error("Error fetching friends attended events for user {}", userId, e);
        }
        return eventIds;
    }
}
