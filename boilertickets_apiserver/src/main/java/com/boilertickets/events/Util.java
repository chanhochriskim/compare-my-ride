package com.boilertickets.events;

import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.model.EventDTO;

public class Util {
    public static EventDTO validateEventCreate(EventCreate ec) {
        if (ec.getName() == null || ec.getName().isEmpty()) {
            throw new IllegalArgumentException("Event name cannot be null or empty");
        }
        if (ec.getDateTime() == null) {
            throw new IllegalArgumentException("Event dateTime cannot be null");
        }
        return new EventDTO(ec);
    }
}
