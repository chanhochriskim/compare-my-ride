package com.boilertickets.events;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.boilertickets.events.api.AttendingApi;
import com.boilertickets.events.api.DefaultApi;
import com.boilertickets.events.api.EventIdApi;
import com.boilertickets.events.api.FriendsApi;
import com.boilertickets.events.api.model.AttendingPostRequest;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.model.Event;
import com.boilertickets.model.UserAuthDetail;
import com.boilertickets.Util;
import com.boilertickets.events.EventsUtil;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/events")
public class EventsApi implements AttendingApi, DefaultApi, EventIdApi, FriendsApi {
    Logger l = LoggerFactory.getLogger(EventsApi.class);

    @Override
    public ResponseEntity<List<EventDTO>> friendsAttendingFriendIdGet(UUID friendId) {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        UserAuthDetail u = null;
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        } else {
            u = opUser.get();
        }
        ResponseEntity<List<EventDTO>> response = null;
        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isPresent()) {
            EventDB conn = opDb.get();
            Optional<Boolean> opIsFriend = conn.usersAreFriends(u.getUserId(), friendId);
            if (opIsFriend.isEmpty() || !opIsFriend.get()) {
                // users are not friends
                response = ResponseEntity.status(403).build();
            } else {
                Optional<List<Event>> opEvents = conn.getEventsUserisAttending(friendId);
                if (opEvents.isPresent()) {
                    {
                        List<Event> events = opEvents.get();
                        List<EventDTO> eventDTOs = events.stream().map(e -> (EventDTO) e)
                                .collect(Collectors.toList());
                        response = ResponseEntity.ok(eventDTOs);
                    }
                }

            }
        } else {
            l.error("Could not build db connection");
            response = ResponseEntity.status(501).build();
        }
        return response;
    }

    @Override
    public ResponseEntity<List<EventDTO>> friendsAttendingGet() {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        UserAuthDetail u = null;
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        } else {
            u = opUser.get();
        }
        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isPresent()) {
            EventDB conn = opDb.get();
            Optional<List<Event>> opEvents = conn.getVisibleEventsFriendsAreAttending(u.getUserId());
            if (opEvents.isPresent()) {
                List<Event> events = opEvents.get();
                List<EventDTO> eventDTOs = events.stream().map(e -> (EventDTO) e)
                        .collect(Collectors.toList());
                return ResponseEntity.ok(eventDTOs);
            } else {
                return ResponseEntity.status(501).build();
            }
        } else {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
    }

    @Override
    public ResponseEntity<List<EventDTO>> friendsGet() {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        UserAuthDetail u = null;
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        } else {
            u = opUser.get();
        }
        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isPresent()) {
            EventDB conn = opDb.get();
            Optional<List<Event>> opEvents = conn.getVisibleEventsHostedByFriends(u.getUserId());
            if (opEvents.isPresent()) {
                List<Event> events = opEvents.get();
                List<EventDTO> eventDTOs = events.stream().map(e -> (EventDTO) e)
                        .collect(Collectors.toList());
                return ResponseEntity.ok(eventDTOs);
            } else {
                return ResponseEntity.status(501).build();
            }
        } else {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
    }

    @Override
    public ResponseEntity<Void> eventIdDelete(UUID eventId) {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        UserAuthDetail u = opUser.get();

        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isEmpty()) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }

        EventDB conn = opDb.get();

        // Example intended behavior: only event owner can delete; return 204 on success
        boolean deleted = conn.deleteEvent(u.getUserId(), eventId);
        if (deleted) {
            return ResponseEntity.status(204).build();
        } else {
            return ResponseEntity.status(403).build();
        }
    }

    @Override
    public ResponseEntity<EventDTO> eventIdGet(UUID eventId) {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }

        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isEmpty()) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        EventDB conn = opDb.get();

        Optional<Event> opEvent = conn.getEventById(eventId);
        if (opEvent.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        Event e = opEvent.get();
        return ResponseEntity.ok((EventDTO) e);
    }

    @Override
    public ResponseEntity<Void> eventIdPatch(UUID eventId, @Valid EventCreate eventCreate) {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        UserAuthDetail u = opUser.get();

        Event validated;
        try {
            validated = EventsUtil.validateEventCreate(eventCreate);
        } catch (IllegalArgumentException ex) {
            l.error("Invalid eventCreate: {}", ex.getMessage());
            return ResponseEntity.badRequest().build();
        }

        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isEmpty()) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        EventDB conn = opDb.get();

        boolean ok = conn.updateEvent(u.getUserId(), eventId, validated);
        if (ok) {
            return ResponseEntity.noContent().build();
        } else {
            return ResponseEntity.status(403).build();
        }
    }

    @Override
    public ResponseEntity<List<EventDTO>> rootGet(@Valid String q, @Valid Double lat, @Valid Double lon,
            @Valid Integer radiusMeters, @Valid OffsetDateTime startDate, @Valid OffsetDateTime endDate) {
        // search for events
        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isEmpty()) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        EventDB conn = opDb.get();

        Optional<List<Event>> opEvents = conn.searchEvents(q, lat, lon, radiusMeters, startDate, endDate);
        if (opEvents.isEmpty()) {
            return ResponseEntity.ok(List.of());
        }
        List<EventDTO> dtos = opEvents.get().stream().map(e -> (EventDTO) e).collect(Collectors.toList());
        return ResponseEntity.ok(dtos);
    }

    @Override
    public ResponseEntity<EventDTO> rootPost(@Valid EventCreate eventCreate) {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        UserAuthDetail u = opUser.get();

        Event validated;
        try {
            validated = EventsUtil.validateEventCreate(eventCreate);
        } catch (IllegalArgumentException ex) {
            l.error("Invalid eventCreate: {}", ex.getMessage());
            return ResponseEntity.badRequest().build();
        }

        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isEmpty()) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        EventDB conn = opDb.get();

        Optional<Event> created = conn.createEvent(u.getUserId(), validated);
        if (created.isEmpty()) {
            return ResponseEntity.status(500).build();
        }
        return ResponseEntity.status(201).body((EventDTO) created.get());
    }

    @Override
    public ResponseEntity<List<EventDTO>> attendingGet() {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        UserAuthDetail u = opUser.get();

        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isEmpty()) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        EventDB conn = opDb.get();

        Optional<List<Event>> opEvents = conn.getEventsUserisAttending(u.getUserId());
        if (opEvents.isEmpty()) {
            return ResponseEntity.ok(List.of());
        }
        List<EventDTO> dtos = opEvents.get().stream().map(e -> (EventDTO) e).collect(Collectors.toList());
        return ResponseEntity.ok(dtos);
    }

    @Override
    public ResponseEntity<Void> attendingPost(@Valid AttendingPostRequest attendingPostRequest) {
        Optional<UserAuthDetail> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        UserAuthDetail u = opUser.get();

        Optional<EventDB> opDb = EventDB.getConnection();
        if (opDb.isEmpty()) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        EventDB conn = opDb.get();

        UUID eventId = attendingPostRequest.getEventId();
        boolean attending = Boolean.TRUE.equals(attendingPostRequest.getAttending());

        boolean ok = conn.setUserAttending(u.getUserId(), eventId, attending);
        if (ok) {
            return ResponseEntity.noContent().build();
        } else {
            return ResponseEntity.status(403).build();
        }
    }

}