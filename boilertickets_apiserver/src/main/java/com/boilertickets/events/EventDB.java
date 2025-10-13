package com.boilertickets.events;

import java.lang.StackWalker.Option;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.stereotype.Repository;

import com.boilertickets.model.Event;
import com.boilertickets.model.UserAuthDetail;

@Repository
public class EventDB extends EventDBPostgres {
    public static Optional<EventDB> getConnection() {
        return Optional.of(new EventDB());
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
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'searchEvents'");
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
