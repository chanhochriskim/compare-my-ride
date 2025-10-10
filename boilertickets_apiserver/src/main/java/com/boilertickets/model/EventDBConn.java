package com.boilertickets.model;
import java.util.UUID;
import java.util.Optional;

public interface EventDBConn {

    Optional<Event> getEventByID(UUID _EventID);

}