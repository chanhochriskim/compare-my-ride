package com.boilertickets.events;
import java.util.UUID;

import com.boilertickets.model.Event;

import java.util.Optional;

public interface EventDBConn {

    Optional<Event> getEventByID(UUID _EventID);
    void deleteEventByID(UUID _EventID);
    void insertEvent(Event event);

}