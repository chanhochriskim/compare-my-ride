package com.boilertickets.notifications;

import com.boilertickets.model.Notification;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class NotificationScheduler {

    private final NotificationDB notificationDB = NotificationDBPostgres.getInstance();

    @Scheduled(fixedRate = 60000) // Run every minute
    public void sendDueNotifications() {
        List<Notification> dueNotifications = notificationDB.getAndClearDueNotifications();
        for (Notification notification : dueNotifications) {
            // TODO: Implement sending logic (e.g., via Firebase Cloud Messaging)
            System.out.println("Sending notification to user " + notification.getUserId() + ": " + notification.getMessage());
        }
    }
}
