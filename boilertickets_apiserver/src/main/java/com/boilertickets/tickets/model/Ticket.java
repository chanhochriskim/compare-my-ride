package com.boilertickets.tickets.model;

import java.util.UUID;

public class Ticket {

    private UUID id;
    private UUID eventId;
    private UUID ownerId;
    private String secret;

    public Ticket() {
    }

    public Ticket(UUID id, UUID eventId, UUID ownerId, String secret) {
        this.id = id;
        this.eventId = eventId;
        this.ownerId = ownerId;
        this.secret = secret;
    }

    public UUID getId() {
        return id;
    }

    public void setId(UUID id) {
        this.id = id;
    }

    public UUID getEventId() {
        return eventId;
    }

    public void setEventId(UUID eventId) {
        this.eventId = eventId;
    }

    public UUID getOwnerId() {
        return ownerId;
    }

    public void setOwnerId(UUID ownerId) {
        this.ownerId = ownerId;
    }

    public String getSecret() {
        return secret;
    }

    public void setSecret(String secret) {
        this.secret = secret;
    }
}
