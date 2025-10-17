package com.boilertickets.notifications;

import com.boilertickets.model.Notification;

import java.util.List;
import java.util.UUID;

public abstract class NotificationDB {
    public abstract void addNotification(UUID eventId, UUID userId, String message);

    public abstract List<Notification> getAndClearDueNotifications();
}

