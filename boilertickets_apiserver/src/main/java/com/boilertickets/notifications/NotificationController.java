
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

@RestController
public class NotificationController implements NotificationsApi {

    private final NotificationDB notificationDB = NotificationDBPostgres.getInstance();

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
        // This endpoint is defined as "Get all notifications for a user".
        // However, the existing DB method `getAndClearDueNotifications` is not user-specific.
        // The other new method `getNotificationsByUserId` requires a user ID.
        // There is no user information in this request to get notifications for a specific user.
        // I will assume for now that we want to get all notifications for a hardcoded user for demonstration purposes.
        // This should be replaced with a proper user authentication and authorization mechanism.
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
}
