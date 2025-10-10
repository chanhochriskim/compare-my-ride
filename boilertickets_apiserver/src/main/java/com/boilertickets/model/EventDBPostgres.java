package com.boilertickets.model;

import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Connection;
import java.util.Optional;
import java.util.UUID;

public class EventDBPostgres implements EventDBConn {
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");
    
    private static final String get_event_from_id = "SELECT * FROM Events WHERE _EventID = ?";

    private Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    @Override
    public Optional<Event> getEventByID(UUID _EventID) {
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(get_event_from_id)) {
            
            pstmt.setObject(1, _EventID);
            ResultSet results = pstmt.executeQuery();

            if (results.next()) {
                return Optional.of(new Event(results));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return Optional.empty();
    }
}
