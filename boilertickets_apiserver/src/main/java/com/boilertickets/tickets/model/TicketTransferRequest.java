package com.boilertickets.tickets.model;

import java.util.UUID;

import jakarta.validation.constraints.NotNull;

public class TicketTransferRequest {

    @NotNull
    private UUID toUserId;

    public UUID getToUserId() {
        return toUserId;
    }

    public void setToUserId(UUID toUserId) {
        this.toUserId = toUserId;
    }
}
