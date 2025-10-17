package com.boilertickets.notifications;

import com.boilertickets.model.Notification;

import java.util.List;
import java.util.UUID;
import java.util.Optional;

public abstract class NotificationDB {
    public abstract void addNotification(UUID eventId, UUID userId, String message);

    public abstract List<Notification> getAndClearDueNotifications();

    public abstract Optional<List<com.boilertickets.model.Notification>> getNotificationsByUserId(UUID userId);
    public abstract Optional<com.boilertickets.model.Notification> getNotificationById(UUID notificationId);
    public abstract void createNotification(com.boilertickets.notifications.api.model.NotificationInput notification);
    public abstract void updateNotification(UUID notificationId, com.boilertickets.notifications.api.model.NotificationInput notification);
    public abstract void deleteNotification(UUID notificationId);
}

