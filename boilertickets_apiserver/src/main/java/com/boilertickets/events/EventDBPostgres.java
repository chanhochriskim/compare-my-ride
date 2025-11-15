package com.boilertickets.events;

import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.lang.StackWalker.Option;
import java.net.ConnectException;
import java.sql.Connection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.postgresql.util.PGobject;
import org.slf4j.Logger;
import org.springframework.stereotype.Repository;

import com.boilertickets.events.api.model.EventSearchDTO;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.model.Event;

@Repository
public class EventDBPostgres extends EventDB {

    Logger l = org.slf4j.LoggerFactory.getLogger(EventDBPostgres.class);
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");

    private static final String get_event_from_id = "SELECT * FROM Events WHERE _EventID = ?";
    private static final String get_event_from_title = "SELECT * FROM events WHERE event_name = ? LIMIT 1";
    private static final String delete_event_by_id = "DELETE * FROM Events Where _EventID = ?";
    private static final String insert_event = "INSERT INTO Events (event_name, description, event_date, latitude, longitude, host_id, organizer_id, isPrivate, internal_ticket_count, internal_offerings, external_offerings, minimum_price) VALUES (?, ?, ?, ?, ?, ?::UUID, ?::UUID, ?, ?, ?, ?, ?)";
    private static final String modify_event_location = "UPDATE Events SET Location ? WHERE _EventID = ?";
    private static final String modify_event_name = "UPDATE Events SET name ? WHERE _EventID = ?";
    // XXX : Seems like a typo (dateTime)
    private static final String modify_event_datetime = "UPDATE Events SET dateTime ? WHERE _EventID = ?";
    private static final String modify_event_description = "UPDATE Events SET description ? WHERE _EventID = ?";
    private static final String modify_event_ticket_count = "UPDATE Events SET internalTicketCount ? WHERE _EventID = ?";

    private static final String searchStart = "SELECT * FROM Events WHERE isPrivate = false";
    private static final String filterByMaxPrice = "minimum_price <= ?";
    private static final String filterByDateGT = "event_date >= ?";
    private static final String filterByDateLT = "event_date <= ?";
    private static final String filterByLocation = "ST_DWithin(location_geography, 'SRID=4326;POINT(%f %f)', ?)";
    private static final String filterByText = "(LOWER(event_name) LIKE LOWER(?) OR LOWER(description) LIKE LOWER(?))";
    private static final String and = " AND ";

    private static final String insert_search = "INSERT INTO event_searches (user_id, search_query, latitude, longitude, search_radius_meters, start_date, end_date, saved) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
    private static final String get_recent_unsaved_searches = "SELECT * FROM event_searches WHERE user_id = ? and saved = false ORDER BY created_at DESC LIMIT 3";
    private static final String get_recent_saved_searches = "SELECT * FROM event_searches WHERE user_id = ? and saved = true ORDER BY created_at DESC LIMIT 3";
    private static final String update_save_unsaved_search = "UPDATE event_searches SET saved = true WHERE user_id = ? AND created_at = ('%s'::timestamp)";
    private static final String update_unsave_saved_search = "UPDATE event_searches SET saved = false WHERE user_id = ? AND created_at = ('%s'::timestamp)";
    private static final String get_events_friends_attending = "SELECT DISTINCT e.* FROM events e INNER JOIN will_attend_events wae ON e.event_id = wae.event_id INNER JOIN friendships f ON wae.user_id = f.friend_id WHERE f.user_id = ? AND (e.isPrivate = false OR (e.isPrivate = true AND e.event_id IN (SELECT event_id FROM interested_in_event WHERE user_id = ?)))";
    private static final String get_events_friends_interested = "SELECT DISTINCT e.* FROM events e INNER JOIN interested_in_event iie ON e.event_id = iie.event_id INNER JOIN friendships f ON iie.user_id = f.friend_id WHERE f.user_id = ? AND (e.event_type = false OR (e.event_type = true AND e.event_id IN (SELECT event_id FROM interested_in_event WHERE user_id = ?)))";
    private static final String get_events_usr_attending = "SELECT e.* FROM Events e JOIN will_attend_events wae ON e._EventID = wae._EventID WHERE wae._UserID = ? AND (e.isPrivate = false OR (e.isPrivate = true AND e._EventID IN (SELECT _EventID FROM interested_in_event WHERE _UserID = ?)))";
    private static final String get_event_date = "SELECT event_date FROM events WHERE event_id = ?";
    private static final String insert_interest = "INSERT INTO interested_in_event (user_id, event_id, expires_at) VALUES (?, ?, ?)";
    private static final String insert_attendance = "INSERT INTO will_attend_events (_AttendID, _UserID, _EventID) VALUES (?, ?, ?)";
    private static final String insert_interest_with_defaults = "Insert into interested_in_events (user_id, event_id, expires_at) Values (?, ?, ?)";

    private static final String filterByLocationSafe = "ST_DWithin(location_geography, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography, ?)";
    private static final String orderByDistance = "ORDER BY ST_Distance(location_geography, ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography)";
    private static final String limitResults = "LIMIT 10"; //max 10 for now

    private static final String get_event_lat = "SELECT latitude FROM Events WHERE _EventID = ?";
    private static final String get_event_lon = "SELECT longitude FROM Events WHERE _EventID = ?";

    private static EventDBPostgres instance = null;

    public static Optional<EventDB> getInstance() {
        if (instance == null) {
            instance = new EventDBPostgres();
        }
        return Optional.of(instance);
    }

    private static Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    @Override
    public Optional<Event> getEventByID(UUID eventId) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(get_event_from_id)) {

            pstmt.setObject(1, eventId);
            ResultSet results = pstmt.executeQuery();

            if (results.next()) {
                return Optional.<Event>of(new Event(results));
            }
        } catch (SQLException e) {
            l.error("Error getting event by id", e);
        }
        return Optional.empty();
    }

    @Override
    public Optional<Event> getEventByTitle(String eventTitle) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(get_event_from_title)) {

            pstmt.setString(1, eventTitle);
            ResultSet results = pstmt.executeQuery();

            if (results.next()) {
                return Optional.<Event>of(new Event(results));
            }
        } catch (SQLException e) {
            l.error("Error getting event by title: {}", eventTitle, e);
        }
        return Optional.empty();
    }

    @Override
    public Optional<Boolean> usersAreFriends(UUID userId, UUID friendId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'userIsFriendsWith'");
    }

    @Override
    public Optional<List<Event>> getEventsUserisAttending(UUID userId) {
        List<Event> events = new java.util.ArrayList<>();
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(get_events_usr_attending)) {

            pstmt.setObject(1, userId);
            pstmt.setObject(2, userId);

            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                events.add(new Event(results));
            }
            return Optional.of(events);

        } catch (SQLException e) {
            l.error("Error fetching events for user {}", userId, e);
            return Optional.empty();
        }
    }

    @Override
    public Optional<List<Event>> getVisibleEventsFriendsAreAttending(UUID userId) {
        List<Event> events = new java.util.ArrayList<>();
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(get_events_friends_attending)) {

            pstmt.setObject(1, userId);
            pstmt.setObject(2, userId);

            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                events.add(new Event(results));
            }
            return Optional.of(events);

        } catch (SQLException e) {
            l.error("Error fetching events for friends of user {}", userId, e);
            return Optional.empty();
        }
    }

    @Override
    public Optional<List<Event>> getEventsFriendsAreInterestedIn(UUID userId) {
        List<Event> events = new java.util.ArrayList<>();
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(get_events_friends_interested)) {

            pstmt.setObject(1, userId);
            pstmt.setObject(2, userId);

            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                events.add(new Event(results));
            }
            return Optional.of(events);

        } catch (SQLException e) {
            l.error("Error fetching events friends are interested in for user {}", userId, e);
            return Optional.empty();
        }
    }

    @Override
    public Optional<List<Event>> getVisibleEventsHostedByFriends(UUID userId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'getEventsHostedByFriends'");
    }

    // TODO: implement data-store interaction methods below
    @Override
    public boolean deleteEvent(UUID ownerId, UUID eventId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'deleteEvent'");
    }

    // public Optional<Event> getEventById(UUID eventId) {
    // // TODO Auto-generated method stub
    // throw new UnsupportedOperationException("Unimplemented method
    // 'getEventById'");
    // }
    @Override
    public boolean updateEvent(UUID ownerId, UUID eventId, Event updated) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'updateEvent'");
    }

    @Override
    public Optional<List<Event>> searchEvents(String q, Double lat, Double lon, Integer radiusMeters,
            java.time.OffsetDateTime startDate, java.time.OffsetDateTime endDate, Double maxPrice) {
        String sqlStatement = searchStart;
        if (q != null && !q.isEmpty()) {
            l.info("Filtering by string q");
            sqlStatement += and + filterByText;
        }
        if (lat != null && lon != null && radiusMeters != null && radiusMeters > 0) {
            l.info("Filtering by location lat/lon/radius" + lat + " " + lon + " " + radiusMeters);
            sqlStatement += and + String.format(filterByLocation, lat, lon);
        }
        if (startDate != null) {
            l.info("Filtering by startdate" + startDate.toString());
            sqlStatement += and + filterByDateGT;
        }
        if (endDate != null) {
            l.info("Filtering by enddate" + endDate.toString());
            sqlStatement += and + filterByDateLT;
        }
        if (maxPrice != null) {
            l.info("Filtering by maxPrice" + maxPrice);
            sqlStatement += and + filterByMaxPrice;
        }
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sqlStatement)) {
            int paramIndex = 1;
            if (q != null && !q.isEmpty()) {
                String likeQ = "%" + q + "%";
                pstmt.setString(paramIndex++, likeQ);
                pstmt.setString(paramIndex++, likeQ);
            }
            if (lat != null && lon != null && radiusMeters != null && radiusMeters > 0) {
                pstmt.setInt(paramIndex++, radiusMeters);
            }
            if (startDate != null) {
                pstmt.setObject(paramIndex++, startDate);
            }
            if (endDate != null) {
                pstmt.setObject(paramIndex++, endDate);
            }
            if (maxPrice != null) {
                pstmt.setDouble(paramIndex++, maxPrice);
            }
            l.info("Executing query: " + pstmt.toString());
            ResultSet results = pstmt.executeQuery();
            List<Event> events = new java.util.ArrayList<>();
            while (results.next()) {
                events.add(new Event(results));
            }
            // l.info(String.format("Found %d events: passing to api {}", events.size()),
            // events);
            return Optional.of(events);
        } catch (Exception e) {
            l.error("Error executing sql query", e);
            return Optional.empty();
        }
    }

    @Override
    public Optional<Event> createEvent(UUID ownerId, Event toCreate) {
        try {
            insertEvent((Event) toCreate.hostId(ownerId).organizerId(ownerId));
            return Optional.of(toCreate);
        } catch (Exception e) {
            l.error("Error inserting event" + e.getMessage());
            return Optional.<Event>empty();
        }
    }

    @Override
    public boolean setUserAttending(UUID userId, UUID eventId, boolean attending) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'setUserAttending'");
    }
    // still need delete, insert, modify

    // having this be void seems like a bad idea
    @Override
    public void deleteEventByID(UUID _EventID) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(delete_event_by_id)) {

            pstmt.setObject(1, _EventID);
            pstmt.executeQuery();

        } catch (SQLException e) {
            l.error("Error deleting event by id", e);
        }
    }

    @Override
    public void insertEvent(Event event) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(insert_event)) {
            int i = 1;
            PGobject internalOfferings = new PGobject();
            internalOfferings.setType("json");
            internalOfferings.setValue(event.getInternalOfferingString());
            PGobject externalOfferings = new PGobject();
            externalOfferings.setType("json");
            externalOfferings.setValue(event.getExternalOfferingString());
            pstmt.setString(i++, event.getName());
            pstmt.setString(i++, event.getDescription());
            pstmt.setObject(i++, event.getDateTime());
            pstmt.setDouble(i++, event.getEventLatitude());
            pstmt.setDouble(i++, event.getEventLongitude());
            pstmt.setObject(i++, event.getHostID());
            pstmt.setObject(i++, event.getOrganizerId());
            pstmt.setObject(i++, event.isPrivate());
            pstmt.setInt(i++, event.getInternalTicketCount());
            pstmt.setObject(i++, internalOfferings);
            pstmt.setObject(i++, externalOfferings);
            pstmt.setDouble(i++, event.getMinimumPrice());
            pstmt.executeUpdate();
        } catch (SQLException e) {
            l.error("Error inserting event " + e.getMessage());
        }
    }

    @Override
    public void modifyEventDateTime(UUID _EventUUID, OffsetDateTime dateTime) {
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(modify_event_datetime)) {

            pstmt.setObject(1, dateTime);
            pstmt.setObject(2, _EventUUID);

            pstmt.executeQuery();
        } catch (SQLException e) {
            l.error("Error modifying event date/time", e);
        }
    }

    @Override
    public void modifyEventLocation(UUID _EventUUID, Location location) {
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(modify_event_location)) {

            pstmt.setObject(1, location);
            pstmt.setObject(2, _EventUUID);

            pstmt.executeQuery();
        } catch (SQLException e) {
            l.error("Error modifying event location", e);
        }
    }

    @Override
    public void modifyEventName(UUID _EventUUID, String name) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(modify_event_name)) {

            pstmt.setString(1, name);
            pstmt.setObject(2, _EventUUID);

            pstmt.executeQuery();
        } catch (SQLException e) {
            l.error("Error modifying event name", e);
        }
    }

    @Override
    public void modifyDescription(UUID _EventUUID, String desc) {
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(modify_event_description)) {

            pstmt.setString(1, desc);
            pstmt.setObject(2, _EventUUID);

            pstmt.executeQuery();
        } catch (SQLException e) {
            l.error("Error modifying event description", e);
        }
    }

    @Override
    public void modifyTicketCount(UUID _EventUUID, int count) {
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(modify_event_ticket_count)) {

            pstmt.setInt(1, count);
            pstmt.setObject(2, _EventUUID);

            pstmt.executeQuery();
        } catch (SQLException e) {
            l.error("Error modifying event ticket count", e);
        }
    }

    @Override
    public String getEventLink(UUID _EventID) {
        String eventLink = "/invite" + _EventID.toString();

        return eventLink;
    }

    // this is the method to mark user as invited to a private event
    @Override
    public void inviteUser(UUID user, UUID event) {
        try (Connection conn = getConnection()) {
            OffsetDateTime eventDate = null;
            try (PreparedStatement pstmt1 = conn.prepareStatement(get_event_date)) {
                pstmt1.setObject(1, event);
                ResultSet rs = pstmt1.executeQuery();
                if (rs.next()) {
                    eventDate = rs.getObject("event_date", OffsetDateTime.class);
                } else { // we didn't get a date - bad (event dne)
                    throw new Error("Event does not exist");
                }
            }

            OffsetDateTime expiresAt = eventDate.plusDays(1);

            try (PreparedStatement pstmt2 = conn.prepareStatement(insert_interest)) {
                pstmt2.setObject(1, user);
                pstmt2.setObject(2, event);
                pstmt2.setObject(3, expiresAt);
                pstmt2.executeUpdate();
            }
        } catch (SQLException e) {
            l.error("Error inviting user to event", e);
        }
    }

    @Override
    public void markUserAsAttending(UUID user, UUID event) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(insert_attendance)) {

            pstmt.setObject(1, UUID.randomUUID());
            pstmt.setObject(2, user);
            pstmt.setObject(3, event);

            pstmt.executeUpdate();
        } catch (SQLException e) {
            l.error("Error marking user as attending event", e);
        }
    }

    @Override
    public void markEventAsInterested(UUID user, UUID event) {
        try (Connection conn = getConnection()) {
            PreparedStatement datePs = conn.prepareStatement(get_event_date);
            datePs.setObject(1, event);
            ResultSet dateRs = datePs.executeQuery();
            OffsetDateTime eventDate = OffsetDateTime.now();
            if (dateRs.next()) {
                eventDate = dateRs.getObject("event_date", OffsetDateTime.class);
            } else { // we didn't get a date - bad (event dne)
                throw new Error("Event does not exist");
            }
            PreparedStatement interestPs = conn.prepareStatement(insert_interest_with_defaults);
            int i = 1;
            interestPs.setObject(i++, user);
            interestPs.setObject(i++, event);
            interestPs.setObject(i++, eventDate);
            interestPs.executeQuery();

        } catch (SQLException e) {
            l.error("Error marking event as interested", e);
        }

    }

    @Override
    public void insertEventSearch(UUID userId, EventSearchDTO eventSearchDTO) {
        try (Connection conn = getConnection()) {
            PreparedStatement pstmt = conn.prepareStatement(insert_search);
            pstmt.setObject(1, userId);
            pstmt.setString(2, eventSearchDTO.getSearchQuery());
            pstmt.setDouble(3, eventSearchDTO.getLatitude());
            pstmt.setDouble(4, eventSearchDTO.getLongitude());
            pstmt.setInt(5, eventSearchDTO.getSearchRadiusMeters());
            pstmt.setObject(6, eventSearchDTO.getStartDate());
            pstmt.setObject(7, eventSearchDTO.getEndDate());
            pstmt.setBoolean(8, eventSearchDTO.getSaved() == null ? false : true);
            pstmt.executeUpdate();
        } catch (SQLException e) {
            l.warn("Error inserting event search for user {}: {}", userId, e.getMessage());
        }
    }

    @Override
    public List<EventSearchDTO> getRecentSavedSearchesItem(UUID userId) {
        List<EventSearchDTO> searches = new java.util.ArrayList<>();
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(get_recent_saved_searches)) {

            pstmt.setObject(1, userId);

            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                EventSearchDTO dto = new EventSearchDTO();
                dto.setSearchQuery(results.getString("search_query"));
                dto.setLatitude(results.getDouble("latitude"));
                dto.setLongitude(results.getDouble("longitude"));
                dto.setSearchRadiusMeters(results.getInt("search_radius_meters"));
                dto.setStartDate(results.getObject("start_date", OffsetDateTime.class));
                dto.setEndDate(results.getObject("end_date", OffsetDateTime.class));
                dto.setCreatedAt(results.getObject("created_at", OffsetDateTime.class));
                dto.setSaved(results.getObject("saved", Boolean.class));
                searches.add(dto);
            }
            return searches;

        } catch (SQLException e) {
            l.error("Error fetching recent saved searches for user {}: {}", userId, e.getMessage());
            return searches;
        }
    }

    @Override
    public List<EventSearchDTO> getRecentUnsavedSearchesItem(UUID userId) {
        List<EventSearchDTO> searches = new java.util.ArrayList<>();
        try (Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(get_recent_unsaved_searches)) {

            pstmt.setObject(1, userId);

            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                EventSearchDTO dto = new EventSearchDTO();
                dto.setSearchQuery(results.getString("search_query"));
                dto.setLatitude(results.getDouble("latitude"));
                dto.setLongitude(results.getDouble("longitude"));
                dto.setSearchRadiusMeters(results.getInt("search_radius_meters"));
                dto.setStartDate(results.getObject("start_date", OffsetDateTime.class));
                dto.setEndDate(results.getObject("end_date", OffsetDateTime.class));
                dto.setCreatedAt(results.getObject("created_at", OffsetDateTime.class));
                dto.setSaved(results.getObject("saved", Boolean.class));
                searches.add(dto);
            }
            return searches;

        } catch (SQLException e) {
            l.error("Error fetching recent unsaved searches for user {}: {}", userId, e.getMessage());
            return searches;
        }
    }

    @Override
    public void saveEventSearch(UUID userId, OffsetDateTime createdDateTime) {
        try (Connection conn = getConnection()) {
            String newQuery = String.format(update_save_unsaved_search, createdDateTime.toString());
            PreparedStatement pstmt = conn.prepareStatement(newQuery);
            pstmt.setObject(1, userId);
            l.error(pstmt.toString());
            pstmt.executeUpdate();
        } catch (SQLException e) {
            l.error("Error updating save status for event search for user {}: {}", userId, e.getMessage());
        }
    }

    @Override
    public void unsaveEventSearch(UUID userId, OffsetDateTime createdDateTime) {
        try (Connection conn = getConnection()) {
            String newQuery = String.format(update_unsave_saved_search, createdDateTime.toString());
            PreparedStatement pstmt = conn.prepareStatement(newQuery);
            pstmt.setObject(1, userId);
            l.error(pstmt.toString());
            pstmt.executeUpdate();
        } catch (SQLException e) {
            l.error("Error updating save status for event search for user {}: {}", userId, e.getMessage());
        }
    }
//}

    // latitude method
    @Override
    public Optional<Double> getEventLatitude(UUID _EventID) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(get_event_lat)) {
            pstmt.setObject(1, _EventID);
            ResultSet results = pstmt.executeQuery();
            if (results.next()) {
                return Optional.of(results.getDouble("latitude"));
            }
        } catch (SQLException e) {
            l.error("Error fetching latitude for event {}: {}", _EventID, e.getMessage());
        }
        return Optional.empty();
    }

    // longitude method
    @Override
    public Optional<Double> getEventLongitude(UUID _EventID) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(get_event_lon)) {
            pstmt.setObject(1, _EventID);
            ResultSet results = pstmt.executeQuery();
            if (results.next()) {
                return Optional.of(results.getDouble("longitude"));
            }
        } catch (SQLException e) {
            l.error("Error fetching longitude for event {}: {}", _EventID, e.getMessage());
        }
        return Optional.empty();
    }

    @Override
    public Optional<List<Event>> getRecommendationsByLocation(Double lat, Double lon, Integer radiusMeters) {
        String sqlStatement = searchStart; // SELECT * FROM Events WHERE isPrivate = false -> just all public event
        
        sqlStatement += and + filterByLocationSafe; // filter by location
        sqlStatement += and + filterByDateGT; // only recommend future ones
        
        sqlStatement += " " + orderByDistance;
        sqlStatement += " " + limitResults; // HACK: change later

        List<Event> events = new java.util.ArrayList<>();
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sqlStatement)) {
            
            int paramIndex = 1;
            
            // filterByLocationSafe
            // PostGIS ST_MakePoint expects (lon, lat), but method receives (lat, lon), so swap them
            pstmt.setDouble(paramIndex++, lon); // First parameter: longitude
            pstmt.setDouble(paramIndex++, lat); // Second parameter: latitude
            pstmt.setInt(paramIndex++, radiusMeters);

            // filterByDateGT ("event_date >= ?")
            pstmt.setObject(paramIndex++, OffsetDateTime.now());

            // orderByDistance - also needs (lon, lat) for PostGIS
            pstmt.setDouble(paramIndex++, lon); // First parameter: longitude
            pstmt.setDouble(paramIndex++, lat); // Second parameter: latitude

            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                events.add(new Event(results));
            }
            l.info(String.format("Found %d location-based recommendations for lat/lon: %f/%f", events.size(), lat, lon));
            return Optional.of(events);

        } catch (SQLException e) {
            l.error("Error fetching location-based recommendations", e);
            return Optional.empty();
        }
    }

}
