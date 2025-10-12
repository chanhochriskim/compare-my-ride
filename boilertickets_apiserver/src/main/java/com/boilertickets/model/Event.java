package com.boilertickets.model;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collector;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import com.boilertickets.Util;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.events.api.model.ExternalTicketOffering;
import com.boilertickets.events.api.model.InternalTicketOffering;
import com.boilertickets.events.api.model.Location;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.*;

public class Event extends EventDTO {

    // if anyone thinks a bool would be easier than just do that ig
    public enum EventType {
        PUBLIC,
        PRIVATE;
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

    public Event(UUID eventId, String name, String description, OffsetDateTime dateTime, Location location, UUID hostId,
            UUID organizerId, EventType eventType,
            Integer internalTicketCount,
            List<InternalTicketOffering> internalOfferings,
            List<ExternalTicketOffering> externalOfferings) {
        super.setEventId(eventId);
        super.name(name);
        super.setDescription(description);
        super.setDateTime(dateTime);
        super.setLocation(location);
        super.setHostId(hostId);
        super.setOrganizerId(organizerId);
        super._private(eventType == EventType.PRIVATE);
        super.setInternalTicketCount(internalTicketCount);
        super.setInternalOfferings(internalOfferings);
        super.setExternalOfferings(externalOfferings);
    }

    public Event(ResultSet rs) throws SQLException {
        new Event(
                (UUID) rs.getObject("_EventID"),
                rs.getString("name"),
                rs.getString("description"),
                rs.getObject("dateTime", OffsetDateTime.class),
                new Location().latitude(rs.getDouble("latitude")).longitude(rs.getDouble("longitude")),
                (UUID) rs.getObject("hostId"),
                (UUID) rs.getObject("organizerId"),
                rs.getBoolean("_private") ? EventType.PRIVATE : EventType.PUBLIC,
                rs.getInt("internalTicketCount"),
                new ArrayList<InternalTicketOffering>(
                        Util.internalTicketOfferingFromJson(rs.getString("internal_offerings"))), // TODO: implement
                                                                                                  // json
                                                                                                  // deserialization
                new ArrayList<ExternalTicketOffering>(
                        Util.externalTicketOfferingFromJson(rs.getString("external_offerings"))) // TODO: implement json
                                                                                                                                                                                                   // deserialization
                    );
    }
                                                                                                 
    public String getName() {
        return super.getName();
    }

    public String getDescription() {
        return super.getDescription();
    }

    public OffsetDateTime getDateTime() {
        return super.getDateTime();
    }

    public Location getLocation() {
        return super.getLocation();
    }

    public UUID getHostId() {
        return super.getHostId();
    }

    public UUID getOrganizerId() {
        return super.getOrganizerId();
    }

    public UUID getEventID() {
        return super.getEventId();
    }
    public EventType getEventType() {
        return super.getPrivate() ? EventType.PRIVATE : EventType.PUBLIC;
    }

    public Integer getInternalTicketCount() {
        return super.getInternalTicketCount();
    }

    public String getInternalOfferingString() {
        return Util.internalTicketOfferingToJson(super.getInternalOfferings());
    }

    public String getExternalOfferingString() {
        return Util.externalTicketOfferingToJson(super.getExternalOfferings());
    }

    public double getEventLatitude() {
        return super.getLocation().getLatitude();
    }

    public double getEventLongitude() {
        return super.getLocation().getLongitude();
    }
    public UUID getHostID() {
        return super.getHostId();
    }
}
