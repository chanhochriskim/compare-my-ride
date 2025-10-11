package com.boilertickets.model;

import java.util.ArrayList;
import java.util.UUID;
import java.util.stream.Collector;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.events.api.model.ExternalTicketOffering;

import java.time.*;

public class Event extends EventDTO {

    // if anyone thinks a bool would be easier than just do that ig
    public enum EventType {
        PUBLIC,
        PRIVATE;
    }

    public java.util.UUID getEventID() {
        return super.getEventId();
    }

    public void setEventID(java.util.UUID _EventID) {
        super.setEventId(_EventID);
    }

    public EventType getEventType() {
        return super.getPrivate() ? EventType.PRIVATE : EventType.PUBLIC;
    }

    /*
     * priv only has two states: usuers can turn private event public, or public
     * event private
     */
    public void flipEventType() {
        super.setPrivate(!getPrivate());
    }

    public Event(EventCreate ec) {
        super();
        this.setEventId(UUID.randomUUID());
        this.setName(ec.getName());
        this.setDateTime(ec.getDateTime());
        this.setPrivate(ec.getPrivate());
        this.setDescription(ec.getDescription());
        this.setLocation(ec.getLocation());
        this.location(ec.getLocation());
        this.setExternalOfferings(ec.getExternalOfferings());
        this.setInternalOfferings(ec.getInternalOfferings());
    }

}
