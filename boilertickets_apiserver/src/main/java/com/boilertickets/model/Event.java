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

    private Integer popularity;

    public Event(EventDTO e) {
        super.eventId(e.getEventId())
             .name(e.getName())
             .description(e.getDescription())
             .dateTime(e.getDateTime())
             .location(e.getLocation())
             .hostId(e.getHostId())
             .organizerId(e.getOrganizerId())
             ._private(e.getPrivate())
             .internalTicketCount(e.getInternalTicketCount())
             .internalOfferings(e.getInternalOfferings())
             .externalOfferings(e.getExternalOfferings())
             .minimumPrice(e.getMinimumPrice());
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
        this.setInternalTicketCount(0);
        this.setHostId(ec.getHostId());
        this.setOrganizerId(ec.getOrganizerId());
        this.setMinimumPrice(0.0);
    }

    public Event(UUID eventId, String name, String description, OffsetDateTime dateTime, Location location, UUID hostId,
            UUID organizerId, Boolean isPrivate,
            Integer internalTicketCount,
            List<InternalTicketOffering> internalOfferings,
            List<ExternalTicketOffering> externalOfferings, Double minimumPrice, OffsetDateTime createdAt, Integer popularity) {
        super.setEventId(eventId);
        super.name(name);
        super.setDescription(description);
        super.setDateTime(dateTime);
        super.setLocation(location);
        super.setHostId(hostId);
        super.setOrganizerId(organizerId);
        super._private(isPrivate);
        super.setInternalTicketCount(internalTicketCount);
        super.setInternalOfferings(internalOfferings);
        super.setExternalOfferings(externalOfferings);
        super.minimumPrice(minimumPrice);
        super.createdAt(createdAt);
        this.popularity = popularity;
    }

    public Event(ResultSet rs) throws SQLException {
        this(
                (UUID) rs.getObject("event_id"),
                rs.getString("event_name"),
                rs.getString("description"),
                rs.getObject("event_date", OffsetDateTime.class),
                new Location().latitude(rs.getDouble("latitude")).longitude(rs.getDouble("longitude")),
                (UUID) rs.getObject("host_id"),
                (UUID) rs.getObject("organizer_id"),
                rs.getBoolean("isPrivate"),
                rs.getInt("internal_ticket_count"),
                new ArrayList<InternalTicketOffering>(
                        Util.internalTicketOfferingFromJson(rs.getString("internal_offerings"))), // TODO: implement
                                                                                                  // json
                                                                                                  // deserialization
                new ArrayList<ExternalTicketOffering>(
                        Util.externalTicketOfferingFromJson(rs.getString("external_offerings"))), // TODO: implement
                                                                                                  // json
                rs.getDouble("minimum_price"),
                rs.getObject("created_at", OffsetDateTime.class),
                rs.getInt("popularity"));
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

    public Boolean isPrivate() {
        return super.getPrivate();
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

    public Integer getPopularity() {
        return popularity;
    }

    public void setPopularity(Integer popularity) {
        this.popularity = popularity;
    }
}
