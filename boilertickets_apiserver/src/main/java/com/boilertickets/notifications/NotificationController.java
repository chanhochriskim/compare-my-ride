
package com.boilertickets.notifications;

import com.boilertickets.notifications.api.NotificationsApi;
import com.boilertickets.notifications.api.model.Notification;
import com.boilertickets.notifications.api.model.NotificationInput;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import com.boilertickets.auth.services.AuthDBConn;
import com.boilertickets.events.EventDB;
import com.boilertickets.model.Event;
import com.boilertickets.model.User;
import com.boilertickets.notifications.api.RemindMeApi;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

@RestController
public class NotificationController implements NotificationsApi, RemindMeApi {

    private final NotificationDB notificationDB = NotificationDBPostgres.getInstance();
    private final EventDB eventDB;
    private final AuthDBConn userDB;

    @Autowired
    public NotificationController(EventDB eventDB, AuthDBConn userDB) {
        this.eventDB = eventDB;
        this.userDB = userDB;
    }

    private Notification toApiNotification(com.boilertickets.model.Notification dbNotification) {
        Notification apiNotification = new Notification();
        apiNotification.setEventId(dbNotification.getEventId());
        apiNotification.setUserId(dbNotification.getUserId());
        apiNotification.setSendTime(dbNotification.getSendTime());
        apiNotification.setMessage(dbNotification.getMessage());
        return apiNotification;
    }

    @Override
    public ResponseEntity<List<Notification>> notificationsGet() {
        UUID userId = UUID.fromString("a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11"); // Example UUID
        Optional<List<com.boilertickets.model.Notification>> dbNotifications = notificationDB.getNotificationsByUserId(userId);

        if (dbNotifications.isPresent()) {
            List<Notification> apiNotifications = dbNotifications.get().stream()
                    .map(this::toApiNotification)
                    .collect(Collectors.toList());
            return ResponseEntity.ok(apiNotifications);
        } else {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    @Override
    public ResponseEntity<Void> notificationsNotificationIdDelete(UUID notificationId) {
        notificationDB.deleteNotification(notificationId);
        return ResponseEntity.noContent().build();
    }

    @Override
    public ResponseEntity<Notification> notificationsNotificationIdGet(UUID notificationId) {
        Optional<com.boilertickets.model.Notification> dbNotification = notificationDB.getNotificationById(notificationId);
        if (dbNotification.isPresent()) {
            return ResponseEntity.ok(toApiNotification(dbNotification.get()));
        } else {
            return ResponseEntity.notFound().build();
        }
    }

    @Override
    public ResponseEntity<Void> notificationsNotificationIdPut(UUID notificationId, NotificationInput notificationInput) {
        notificationDB.updateNotification(notificationId, notificationInput);
        return ResponseEntity.ok().build();
    }

    @Override
    public ResponseEntity<Void> notificationsPost(NotificationInput notificationInput) {
        notificationDB.createNotification(notificationInput);
        return ResponseEntity.status(HttpStatus.CREATED).build();
    }

    @Override
    public ResponseEntity<Void> remindMePost(UUID eventId) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String username = authentication.getName();

        Optional<Event> event = eventDB.getEventByID(eventId);
        Optional<User> user = userDB.getUserByUsername(username);

        if (event.isPresent() && user.isPresent()) {
            Event e = event.get();
            User u = user.get();

            LocalDateTime localSendTime = e.getDateTime().toLocalDateTime();
            OffsetDateTime sendTime = localSendTime.atOffset(ZoneOffset.UTC);
            String message = e.getName() + " is happening soon!";

            NotificationInput notificationInput = new NotificationInput();
            notificationInput.setEventId(e.getEventId());
            notificationInput.setUserId(u.getUserId());
            notificationInput.setSendTime(sendTime);
            notificationInput.setMessage(message);

            notificationDB.createNotification(notificationInput);

            return ResponseEntity.status(HttpStatus.CREATED).build();
        } else {
            return ResponseEntity.notFound().build();
        }
    }
}
