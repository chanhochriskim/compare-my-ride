package com.boilertickets.events;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import com.boilertickets.events.api.model.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.boilertickets.Util;
import com.boilertickets.chat.ChatDBPostgres;
import com.boilertickets.chats.api.model.SimpleChat;
import com.boilertickets.events.api.EventIdApi;
import com.boilertickets.model.Event;
import com.boilertickets.model.User;

import jakarta.validation.Valid;

@RestController
@RequestMapping(value = "/events")
public class EventIdController implements EventIdApi {

    Logger l = LoggerFactory.getLogger(EventIdController.class);
    private static EventDB eventDB = EventDBPostgres.getInstance().orElse(null);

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

    /**
     * GET /{eventId}/listings : Get listings for event
     * Get listings for event
     *
     * @param eventId (required)
     * @return success (status code 200)
     */
    @Override
    public ResponseEntity<EventOfferings> eventIdListingsGet(UUID eventId) {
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
        return eventDB.getEventListings(e.getEventID()).map(ResponseEntity::ok).orElse(ResponseEntity.status(501).build());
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
    public ResponseEntity<Void> eventIdMessagePost(UUID eventId, @Valid EventMassMessage eventMassMessage) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();
        Optional<ArrayList<SimpleChat>> opChats = ChatDBPostgres.getAllChatsFromUser(u.getUserId());
        Optional<List<UUID>> eventAttendeeIds = eventDB.getEventAttendees(eventId);
        if (opChats.isEmpty()) {
            l.error("Unable to retrieve chats for user");
            return ResponseEntity.status(501).build();
        }
        if (eventAttendeeIds.isEmpty()) {
            l.error("Unable to retrieve event atendees");
            return ResponseEntity.status(501).build();
        }

        ArrayList<SimpleChat> chats = opChats.get();
        List<UUID> atendeeIds = eventAttendeeIds.get();
        List<SimpleChat> eventChats = new ArrayList<>();

        Iterator<UUID> iterator = atendeeIds.iterator();
        // manual iteration necessary i think? tired rn
        // we remove users with existing chats from our atendeeIds list
        while (iterator.hasNext()) {
            UUID atendee = iterator.next();
            for (SimpleChat chat : chats) {
                if (atendee == chat.getMemberId1() || atendee == chat.getMemberId2()) {
                    eventChats.add(chat);
                    iterator.remove();
                }
            }
        }
        ChatDBPostgres.insertChats(u.getUserId(), atendeeIds)
                .ifPresent(eventChats::addAll);

        Optional<List<OffsetDateTime>> messageTimes = ChatDBPostgres.insertMessageToMultipleChats(u.getUserId(),
                eventChats, eventMassMessage.getMessage());
        if (messageTimes.isPresent()) {
            return ResponseEntity.accepted().build();
        } else {
            return ResponseEntity.status(501).build();
        }

    }

}
