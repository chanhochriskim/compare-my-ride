package com.boilertickets.events;
import java.util.UUID;

import com.boilertickets.events.api.model.Location;
import com.boilertickets.model.Event;

import java.time.OffsetDateTime;
import java.util.Optional;

public interface EventDBConn {

    Optional<Event> getEventByID(UUID _EventID);
    void deleteEventByID(UUID _EventID);
    void insertEvent(Event event);
    void modifyEventDateTime(UUID _EventUUID, OffsetDateTime dateTime);
    void modifyEventLocation(UUID _EventUUID, Location location);
    void modifyEventName(UUID _EventUUID, String name);
    void modifyDescription(UUID _EventUUID, String desc);
    void modifyTicketCount(UUID _EventUUID, int count);
}