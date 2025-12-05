package com.boilertickets.events;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import com.boilertickets.events.api.model.EventDTO;
import org.springframework.stereotype.Repository;

import com.boilertickets.events.api.model.EventSearchDTO;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.model.Event;

@Repository
public abstract class EventDB {

    /**
     * No default implementation is provided here. Callers should obtain a
     * concrete EventDB implementation from their DI container or construct one.
     */
    public static Optional<EventDB> getInstance() {
        return Optional.empty();
    }

    public abstract Optional<Boolean> usersAreFriends(UUID userId, UUID friendId);

    public abstract Optional<List<UUID>> getEventAttendees(UUID eventId);

    public abstract Optional<List<Event>> getEventsUserisAttending(UUID friendId);

    public abstract Optional<List<Event>> getVisibleEventsFriendsAreAttending(UUID userId);

    public abstract Optional<List<Event>> getVisibleEventsHostedByFriends(UUID userId);

    public abstract Optional<List<Event>> getEventsFriendsAreInterestedIn(UUID userId);

    // Data-store interaction methods (left abstract as TODOs)
    public abstract boolean deleteEvent(UUID ownerId, UUID eventId);

    public abstract boolean updateEvent(UUID ownerId, UUID eventId, Event updated);

    public abstract Optional<List<Event>> searchEvents(String q, Double lat, Double lon, Integer radiusMeters,
            java.time.OffsetDateTime startDate, java.time.OffsetDateTime endDate, Double maxPrice);

    public abstract Optional<Event> createEvent(UUID ownerId, Event toCreate);

    public abstract boolean setUserAttending(UUID userId, UUID eventId, boolean attending);

    public abstract Optional<Event> getEventByID(UUID _EventID);

    public abstract void deleteEventByID(UUID _EventID);

    public abstract Optional<Event> insertEvent(Event event);

    public abstract void modifyEventDateTime(UUID _EventUUID, OffsetDateTime dateTime);

    public abstract void modifyEventLocation(UUID _EventUUID, Location location);

    public abstract void modifyEventName(UUID _EventUUID, String name);

    public abstract void modifyDescription(UUID _EventUUID, String desc);

    public abstract void modifyTicketCount(UUID _EventUUID, int count);

    public abstract String getEventLink(UUID _EventID);

    public abstract void inviteUser(UUID user, UUID event);

    public abstract void markUserAsAttending(UUID user, UUID event);

    public abstract void markEventAsInterested(UUID user, UUID event);

    public abstract Optional<List<Event>> getRecommendationsByLocation(Double lat, Double lon, Integer radiusMeters);

    public abstract Optional<Double> getEventLatitude(UUID _EventID);
    
    public abstract Optional<Double> getEventLongitude(UUID _EventID);

    public abstract List<EventSearchDTO> getRecentSavedSearchesItem(UUID userId);
    
    public abstract List<EventSearchDTO> getRecentUnsavedSearchesItem(UUID userId);

    public abstract void saveEventSearch(UUID userId, OffsetDateTime eventSearchDTO);

    public abstract void unsaveEventSearch(UUID userId, OffsetDateTime eventSearchDTO);

    public abstract void insertEventSearch(UUID userId, EventSearchDTO eventSearchDTO);

    public abstract boolean cancelEvent(UUID ownerId, UUID eventId);

    public abstract Optional<List<EventDTO>> getEventsUserIsHosting(UUID userId);

    public abstract List<Double> getEventPriceHistory(String eventName);

    public abstract void incrementEventPopularity(UUID eventId);

    public abstract Optional<Integer> getEventPopularity(UUID eventId);
}

    
