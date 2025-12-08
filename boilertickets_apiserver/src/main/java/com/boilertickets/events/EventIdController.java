package com.boilertickets.events;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

import com.boilertickets.comments.CommentDB;
import com.boilertickets.events.api.model.*;
import com.boilertickets.model.Comment;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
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
    @Autowired
    private CommentDB commentDB; // spring will inject the correct implementation here (commentdbpostgres)

    private CommentDTO toCommentDTO(Comment c) {
        if (c == null) {
            return null;
        }

        CommentDTO dto = new CommentDTO();
        dto.setCommentId(c.getCommentId());
        dto.setEventId(c.getEventId());
        dto.setUserId(c.getUserId());
        dto.setUsername(c.getUsername());
        dto.setContent(c.getContent());
        dto.setCreatedAt(c.getCreatedAt());
        dto.setUpdatedAt(c.getUpdatedAt());
        dto.setDeleted(c.isDeleted());
        return dto;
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

    /**
     * GET /{eventId}/popularity : Get popularity for event
     *
     * @param eventId (required)
     * @return OK (status code 200)
     */
    @Override
    public ResponseEntity<Integer> eventIdPopularityGet(UUID eventId) {
        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        Optional<Integer> popularity = eventDB.getEventPopularity(eventId);
        return popularity.map(ResponseEntity::ok).orElseGet(() -> ResponseEntity.notFound().build());
    }

    /**
     * POST /{eventId}/popularity : Increment popularity for event
     *
     * @param eventId (required)
     * @return OK (status code 200)
     */
    @Override
    public ResponseEntity<Void> eventIdPopularityPost(UUID eventId) {
        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
        eventDB.incrementEventPopularity(eventId);
        return ResponseEntity.noContent().build();
    }


    @Override
    public ResponseEntity<List<CommentDTO>> eventIdCommentsGet(UUID eventId) {
        Optional<User> opUser = Util.getCurrentUser();
        l.info("Getting comments for event {}", eventId);
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdCommentsGet");
            return ResponseEntity.status(501).build();
        }

        if (commentDB == null) {
            l.error("CommentDB not available in eventIdCommentsGet");
            return ResponseEntity.status(501).build();
        }

        List<Comment> comments = commentDB.getCommentsForEvent(eventId);
        List<CommentDTO> dtos = comments.stream()
                                        .map(this::toCommentDTO)
                                        .collect(Collectors.toList());

        return ResponseEntity.ok(dtos);
    }

    @Override
    public ResponseEntity<CommentDTO> eventIdCommentsPost(
        UUID eventId,
        @Valid CommentCreate commentCreate) {
        l.info("posting comment for event {}", eventId);
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdCommentsPost");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        if (commentDB == null) {
            l.error("CommentDB not available in eventIdCommentsPost");
            return ResponseEntity.status(501).build();
        }

        if (commentCreate == null || commentCreate.getContent() == null
            || commentCreate.getContent().trim().isEmpty()) {
            l.warn("Empty comment content for user {}", u.getUserId());
            return ResponseEntity.badRequest().build();
        }

        Comment created = commentDB.addComment(eventId, u.getUserId(), commentCreate.getContent());
        if (created == null) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }

        CommentDTO dto = toCommentDTO(created);
        return ResponseEntity.status(HttpStatus.CREATED).body(dto);
    }

    @Override
    public ResponseEntity<Void> eventIdCommentsCommentIdDelete(
        UUID eventId,
        UUID commentId) {
        l.info("deleting comment for event {}", eventId);
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user in eventIdCommentsCommentIdDelete");
            return ResponseEntity.status(501).build();
        }
        User u = opUser.get();

        if (commentDB == null) {
            l.error("CommentDB not available in eventIdCommentsCommentIdDelete");
            return ResponseEntity.status(501).build();
        }

        boolean deleted = commentDB.softDeleteComment(commentId, u.getUserId());
        if (!deleted) {
            // either not found or not owned by this user
            return ResponseEntity.status(403).build();
        }

        return ResponseEntity.noContent().build();
    }

    /**
     * GET /{eventId} : Get event
     *
     * @param eventId (required)
     * @return Success (status code 200)
     */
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

        List<UUID> atendeeIds = eventAttendeeIds.get();

        List<SimpleChat> existingChats = new ArrayList<>();
        ChatDBPostgres.insertChats(u.getUserId(), atendeeIds);

        for (UUID attendeeId : atendeeIds) {
            ChatDBPostgres.getChatByUsers(u.getUserId(), attendeeId).map(existingChats::add);
        }
        Optional<List<OffsetDateTime>> messageTimes = ChatDBPostgres.insertMessageToMultipleChats(u.getUserId(),
                                                                                                  existingChats, eventMassMessage.getMessage());
        if (messageTimes.isPresent()) {
            return ResponseEntity.accepted().build();
        } else {
            return ResponseEntity.status(501).build();
        }

    }

}
