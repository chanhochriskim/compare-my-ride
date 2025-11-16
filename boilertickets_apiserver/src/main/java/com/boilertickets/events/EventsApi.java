package com.boilertickets.events;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.GetMapping; // I (robert) added this for location recommendation
import org.springframework.web.bind.annotation.RequestParam; 

import com.boilertickets.events.api.AttendingApi;
import com.boilertickets.events.api.DefaultApi;
import com.boilertickets.events.api.EventIdApi;
import com.boilertickets.events.api.FriendsApi;
import com.boilertickets.events.api.InterestedApi;
import com.boilertickets.events.api.model.AttendingPostRequest;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.model.Event;
import com.boilertickets.model.User;
import com.boilertickets.Util;
import com.boilertickets.events.api.SearchesApi;
import com.boilertickets.events.api.model.EventSearchDTO;
import com.boilertickets.events.api.model.EventSearchSaveDTO;
import com.boilertickets.events.api.model.SearchesGet200Response;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/events")
public class EventsApi implements AttendingApi, DefaultApi, EventIdApi, FriendsApi, InterestedApi, SearchesApi {

    Logger l = LoggerFactory.getLogger(EventsApi.class);
    private static EventDB eventDB = EventDBPostgres.getInstance().orElse(null);

    @Override
    public ResponseEntity<List<EventDTO>> friendsAttendingFriendIdGet(UUID friendId) {
        Optional<User> opUser = Util.getCurrentUser();
        User u = null;
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        } else {
            u = opUser.get();
        }
        ResponseEntity<List<EventDTO>> response = null;
        if (eventDB != null) {
            Optional<Boolean> opIsFriend = eventDB.usersAreFriends(u.getUserId(), friendId);
            if (opIsFriend.isEmpty() || !opIsFriend.get()) {
                // users are not friends
                response = ResponseEntity.status(403).build();
            } else {
                Optional<List<Event>> opEvents = eventDB.getEventsUserisAttending(friendId);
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
        Optional<User> opUser = Util.getCurrentUser();
        User u = null;
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        } else {
            u = opUser.get();
        }
        if (eventDB != null) {
            Optional<List<Event>> opEvents = eventDB.getVisibleEventsFriendsAreAttending(u.getUserId());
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
        Optional<User> opUser = Util.getCurrentUser();
        User u = null;
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        } else {
            u = opUser.get();
        }
        if (eventDB != null) {
            Optional<List<Event>> opEvents = eventDB.getVisibleEventsHostedByFriends(u.getUserId());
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
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }

        // Instead of deleting physically, mark as canceled
        boolean canceled = eventDB.cancelEvent(u.getUserId(), eventId);

        if (canceled) {
            l.info("Event {} canceled successfully by host {}", eventId, u.getUserId());
            return ResponseEntity.noContent().build(); // 204 matches spec
        } else {
            return ResponseEntity.status(403).build();
        }
    }

    @Override
    public ResponseEntity<EventDTO> eventIdGet(UUID eventId) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }

        Optional<Event> opEvent = eventDB.getEventByID(eventId);
        if (opEvent.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        Event e = opEvent.get();
        return ResponseEntity.ok((EventDTO) e);
    }

    @Override
    public ResponseEntity<Void> eventIdPatch(UUID eventId, @Valid EventCreate eventCreate) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        Event validated;
        try {
            validated = EventsUtil.validateEventCreate(eventCreate);
        } catch (IllegalArgumentException ex) {
            l.error("Invalid eventCreate: {}", ex.getMessage());
            return ResponseEntity.badRequest().build();
        }
        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        boolean ok = eventDB.updateEvent(u.getUserId(), eventId, validated);
        if (ok) {
            return ResponseEntity.noContent().build();
        } else {
            return ResponseEntity.status(403).build();
        }
    }

    @Override
    public ResponseEntity<List<EventDTO>> rootGet(@Valid String q, @Valid Double lat, @Valid Double lon,
            @Valid Integer radiusMeters, @Valid OffsetDateTime startDate, @Valid OffsetDateTime endDate, @Valid Double maxPrice) {
        // search for events
        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();
        l.info("searching for events q=" + q + " lat=" + lat + " lon=" + lon + " radiusMeters=" + radiusMeters
                + " startDate=" + startDate + " endDate=" + endDate);

        Optional<List<Event>> opEvents = eventDB.searchEvents(q, lat, lon, radiusMeters, startDate, endDate, maxPrice);
        eventDB.insertEventSearch(u.getUserId(), new EventSearchDTO()
                .searchQuery(q)
                .latitude(lat)
                .longitude(lon)
                .searchRadiusMeters(radiusMeters)
                .startDate(startDate)
                .endDate(endDate)
                .maxPrice(maxPrice));
        if (opEvents.isEmpty()) {
            l.info("Returning no events");
            return ResponseEntity.notFound().build();//(List.of());
        }
        l.info("Returning some events");
        List<EventDTO> dtos = new ArrayList<>();
        for (Event e : opEvents.get()) {
            dtos.add(Util.toEventDTO(e));
            l.info("DTO: {}", dtos.get(dtos.size() - 1));
        }
        return ResponseEntity.ok(dtos);
    }

    @Override
    public ResponseEntity<EventDTO> rootPost(@Valid EventCreate eventCreate) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        Event validated;
        try {
            validated = EventsUtil.validateEventCreate(eventCreate);
        } catch (IllegalArgumentException ex) {
            l.error("Invalid eventCreate: {}", ex.getMessage());
            return ResponseEntity.badRequest().build();
        }
        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }

        Optional<Event> created = eventDB.createEvent(u.getUserId(), validated);
        if (created.isEmpty()) {
            return ResponseEntity.status(500).build();
        }
        return ResponseEntity.status(201).body((EventDTO) created.get());
    }

    @Override
    public ResponseEntity<List<EventDTO>> attendingGet() {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }

        Optional<List<Event>> opEvents = eventDB.getEventsUserisAttending(u.getUserId());
        if (opEvents.isEmpty()) {
            return ResponseEntity.ok(List.of());
        }
        List<EventDTO> dtos = opEvents.get().stream().map(e -> (EventDTO) e).collect(Collectors.toList());
        return ResponseEntity.ok(dtos);
    }

    @Override
    public ResponseEntity<Void> attendingPost(@Valid AttendingPostRequest attendingPostRequest) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }

        UUID eventId = attendingPostRequest.getEventId();
        boolean attending = Boolean.TRUE.equals(attendingPostRequest.getAttending());

        boolean ok = eventDB.setUserAttending(u.getUserId(), eventId, attending);
        if (ok) {
            return ResponseEntity.noContent().build();
        } else {
            return ResponseEntity.status(403).build();
        }
    }

    @Override
    public ResponseEntity<Void> interestedPost(@Valid UUID body) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        eventDB.markEventAsInterested(opUser.get().getUserId(), body);
        return ResponseEntity.ok().build();
    }

    // get the current authenticated user, find location, and pass it to your new database method
    // TODO: implement Util.getCurrentUser(), which gets user's location
    // This is new endpoint 4 location based recommendation
    @GetMapping("/recommendations/location") // TODO: might needed to be changed based on our structure (ask Ben later)
    public ResponseEntity<List<EventDTO>> getLocationRecommendations(@Valid Double userLat, @Valid Double userLon) {
        Optional<User> opUser = Util.getCurrentUser();
        User u = null;
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        } else {
            u = opUser.get();
        }

        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }

        if (userLat == null || userLon == null) {
            l.warn("User {} has no location set, cannot provide location recommendations.", u.getUserId());
            return ResponseEntity.ok(List.of()); 
        }

        Integer radiusMeters = 50000; // HACK : 50km

        // call database
        // Note: getRecommendationsByLocation expects (lat, lon) but SQL uses (lon, lat) internally
        Optional<List<Event>> opEvents = eventDB.getRecommendationsByLocation(userLat, userLon, radiusMeters);

        // return result
        if (opEvents.isPresent()) {
            List<Event> events = opEvents.get();
            // XXX: convert List<Event> to List<EventDTO> : copied from other endpoints, might be wrong.
            List<EventDTO> eventDTOs = events.stream().map(e -> (EventDTO) e)
                    .collect(Collectors.toList());
            return ResponseEntity.ok(eventDTOs);
        } else {
            // failed?!
            return ResponseEntity.status(501).build();
        }
    }

    @Override
    public ResponseEntity<SearchesGet200Response> searchesGet() {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in searchesGet");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();
        SearchesGet200Response response = new SearchesGet200Response();
        response.setRecentSavedSearches(eventDB.getRecentSavedSearchesItem(u.getUserId()));
        response.setRecentUnsavedSearches(eventDB.getRecentUnsavedSearchesItem(u.getUserId()));
        return ResponseEntity.ok(response);
    }

    @Override
    public ResponseEntity<List<EventSearchDTO>> searchesSavedGet() {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in searchesSavedGet");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();
        List<EventSearchDTO> savedSearches = eventDB.getRecentSavedSearchesItem(u.getUserId());
        return ResponseEntity.ok(savedSearches);

    }

    @Override
    public ResponseEntity<Void> searchesSavedPost(EventSearchSaveDTO eventSearchSaveDTO) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in searchesSavedPost");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();
        eventDB.saveEventSearch(u.getUserId(), eventSearchSaveDTO.getCreatedAt());
        return ResponseEntity.ok().build();
    }

    @Override
    public ResponseEntity<Void> searchesSavedDelete(@Valid EventSearchSaveDTO eventSearchSaveDTO) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in searchesSavedPost");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();
        eventDB.unsaveEventSearch(u.getUserId(), eventSearchSaveDTO.getCreatedAt());
        return ResponseEntity.ok().build();
    }


}