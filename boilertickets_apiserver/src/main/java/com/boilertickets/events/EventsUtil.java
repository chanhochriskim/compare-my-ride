package com.boilertickets.events;

import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.model.Event;

public class EventsUtil {
    public static Event validateEventCreate(EventCreate ec) {
        if (ec.getName() == null || ec.getName().isEmpty()) {
            throw new IllegalArgumentException("Event name cannot be null or empty");
        }
        if (ec.getDateTime() == null) {
            throw new IllegalArgumentException("Event dateTime cannot be null");
        }
        return new Event(ec);
    }
}
