package com.boilertickets.tickets.model;

import java.util.List;

public class TicketReservationResult {

    public enum Status {
        CONFIRMED,
        SOLD_OUT,
        EVENT_NOT_FOUND,
        ERROR
    }

    private final Status status;
    private final List<Ticket> tickets;

    private TicketReservationResult(Status status, List<Ticket> tickets) {
        this.status = status;
        this.tickets = tickets;
    }

    public static TicketReservationResult confirmed(List<Ticket> tickets) {
        return new TicketReservationResult(Status.CONFIRMED, tickets);
    }

    public static TicketReservationResult soldOut() {
        return new TicketReservationResult(Status.SOLD_OUT, List.of());
    }

    public static TicketReservationResult eventNotFound() {
        return new TicketReservationResult(Status.EVENT_NOT_FOUND, List.of());
    }

    public static TicketReservationResult error() {
        return new TicketReservationResult(Status.ERROR, List.of());
    }

    public Status getStatus() {
        return status;
    }

    public List<Ticket> getTickets() {
        return tickets;
    }
}
