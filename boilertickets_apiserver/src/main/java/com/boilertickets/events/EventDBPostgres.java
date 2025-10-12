package com.boilertickets.events;

import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Connection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.Logger;

import com.boilertickets.model.Event;

public class EventDBPostgres implements EventDBConn {
    Logger l = org.slf4j.LoggerFactory.getLogger(EventDBPostgres.class);
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");

    private static final String get_event_from_id = "SELECT * FROM Events WHERE _EventID = ?";

    private static final String searchStart = "SELECT * FROM Events WHERE ";
    private static final String filterByDateGT = "event_date >= ?";
    private static final String filterByDateLT = "event_date <= ?";
    private static final String filterByLocation = "ST_DWithin(location_geography, ST_MakePoint(?, ?)::geography, ?)";
    private static final String filterByText = "(LOWER(name) LIKE LOWER(?) OR LOWER(description) LIKE LOWER(?))";
    private static final String and = " AND ";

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

    public Optional<Boolean> usersAreFriends(UUID userId, UUID friendId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'userIsFriendsWith'");
    }

    public Optional<List<Event>> getEventsUserisAttending(UUID friendId) {
        // public events + private events where user is invited
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'getPublicEventsUserisAttending'");
    }

    public Optional<List<Event>> getVisibleEventsFriendsAreAttending(UUID userId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'getPublicEventsUserisAttending'");
    }

    public Optional<List<Event>> getVisibleEventsHostedByFriends(UUID userId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'getEventsHostedByFriends'");
    }

    // TODO: implement data-store interaction methods below
    public boolean deleteEvent(UUID ownerId, UUID eventId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'deleteEvent'");
    }

    public Optional<Event> getEventById(UUID eventId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'getEventById'");
    }

    public boolean updateEvent(UUID ownerId, UUID eventId, Event updated) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'updateEvent'");
    }

    public Optional<List<Event>> searchEvents(String q, Double lat, Double lon, Integer radiusMeters,
            java.time.OffsetDateTime startDate, java.time.OffsetDateTime endDate) {
        String sqlStatement = searchStart;
        boolean needsAnd = false;
        if (q != null && !q.isEmpty()) {

            sqlStatement += and + filterByText;
            needsAnd = true;
        }
        if (lat != null && lon != null && radiusMeters != null && radiusMeters > 0) {
            if (needsAnd) {
                sqlStatement += and;
            }
            sqlStatement += filterByLocation;
            needsAnd = true;
        }
        if (startDate != null) {
            if (needsAnd) {
                sqlStatement += and;
            }
            sqlStatement += filterByDateGT;
            needsAnd = true;
        }
        if (endDate != null) {
            if (needsAnd) {
                sqlStatement += and;
            }
            sqlStatement += filterByDateLT;
        }
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(sqlStatement)) {
            int paramIndex = 1;
            if (q != null && !q.isEmpty()) {
                String likeQ = "%" + q + "%";
                pstmt.setString(paramIndex++, likeQ);
                pstmt.setString(paramIndex++, likeQ);
            }
            if (lat != null && lon != null && radiusMeters != null && radiusMeters > 0) {
                pstmt.setDouble(paramIndex++, lon);
                pstmt.setDouble(paramIndex++, lat);
                pstmt.setInt(paramIndex++, radiusMeters);
            }
            if (startDate != null) {
                pstmt.setObject(paramIndex++, startDate);
            }
            if (endDate != null) {
                pstmt.setObject(paramIndex++, endDate);
            }
            l.info(pstmt.toString());
            ResultSet results = pstmt.executeQuery();
            List<Event> events = new java.util.ArrayList<Event>();
            while (results.next()) {
                events.add(new Event(results));
            }
            return Optional.of(events);
        } catch (SQLException e) {
            e.printStackTrace();
            return Optional.empty();
        }
    }

    public Optional<Event> createEvent(UUID ownerId, Event toCreate) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'createEvent'");
    }

    public boolean setUserAttending(UUID userId, UUID eventId, boolean attending) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'setUserAttending'");
    }
}
