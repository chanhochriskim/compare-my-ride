package com.boilertickets.events;

import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Connection;
import java.util.Optional;
import java.util.UUID;

import com.boilertickets.model.Event;

public class EventDBPostgres implements EventDBConn {
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");
    
    private static final String get_event_from_id = "SELECT * FROM Events WHERE _EventID = ?";
    private static final String delete_event_by_id = "DELETE * FROM Events Where _EventID = ?";
    private static final String insert_event = "INSERT INTO public.events (_EventID, name, description, dateTime, latitude, longitude, hostId, organizerId, _private, internalTicketCount, internal_offerings, external_offerings) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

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
                return Optional.<Event>of(new Event(results));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return Optional.empty();
    }

    // still need delete, insert, modify
    

    // having this be void seems like a bad idea
    @Override
    public void deleteEventByID(UUID _EventID) {
        try (Connection conn = getConnection();
              PreparedStatement pstmt = conn.prepareStatement(delete_event_by_id)) {
                
            pstmt.setObject(1, _EventID);
            pstmt.executeQuery();

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void insertEvent(Event event) {
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(insert_event)) {
            
            pstmt.setObject(1, event.getEventID());
            pstmt.setString(2, event.getName());
            pstmt.setString(3, event.getDescription());
            pstmt.setObject(4, event.getDateTime());
            pstmt.setDouble(5, event.getEventLatitude());
            pstmt.setDouble(5, event.getEventLongitude());
            pstmt.setObject(6, event.getHostID());
            pstmt.setObject(7, event.getOrganizerId());
            pstmt.setObject(8, event.getEventType());
            pstmt.setInt(10, event.getInternalTicketCount());
            pstmt.setString(11, event.getExternalOfferings());
            pstmt.setString(12, event.getExternalOfferings());
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
