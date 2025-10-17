package com.boilertickets.notifications;

import com.boilertickets.model.Notification;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class NotificationDBPostgres extends NotificationDB {

    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");

    private static final String insert_notifications = "INSERT INTO notifications (send_time, event_id, user_id, message) VALUES (?, ?, ?, ?)";
    private static final String get_and_clear_due_notifications = "DELETE FROM notifications WHERE send_time <= NOW() RETURNING *";
    private static final String get_dateTime = "SELECT dateTime FROM events WHERE _EventID = ?";

    private static Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    @Override
    public void addNotification(UUID eventId, UUID userId, String message) {
        try (Connection conn = getConnection()) {
            OffsetDateTime eventTime;
            try (PreparedStatement pstmt = conn.prepareStatement(get_dateTime)) {
                pstmt.setObject(1, eventId);
                ResultSet rs = pstmt.executeQuery();
                if (!rs.next()) {
                    throw new SQLException("Event not found: " + eventId);
                }
                eventTime = rs.getObject("dateTime", OffsetDateTime.class);
            }

            Timestamp notificationTimestamp;
            Timestamp createdAtTimestamp;
            try (PreparedStatement pstmt = conn.prepareStatement("SELECT notification_time, created_at FROM users WHERE user_id = ?")) {
                pstmt.setObject(1, userId);
                ResultSet rs = pstmt.executeQuery();
                if (!rs.next()) {
                    throw new SQLException("User not found: " + userId);
                }
                notificationTimestamp = rs.getTimestamp("notification_time");
                createdAtTimestamp = rs.getTimestamp("created_at");
            }

            Duration notificationOffset = Duration.between(createdAtTimestamp.toInstant(), notificationTimestamp.toInstant());
            OffsetDateTime sendTime = eventTime.minus(notificationOffset);

            try (PreparedStatement pstmt = conn.prepareStatement(insert_notifications)) {
                pstmt.setObject(1, sendTime);
                pstmt.setObject(2, eventId);
                pstmt.setObject(3, userId);
                pstmt.setString(4, message);
                pstmt.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Notification> getAndClearDueNotifications() {
        List<Notification> notifications = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(get_and_clear_due_notifications)) {

            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                notifications.add(new Notification(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return notifications;
    }
}
