package com.boilertickets.tickets;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.stereotype.Repository;

import com.boilertickets.tickets.model.Ticket;
import com.boilertickets.tickets.model.TicketReservationResult;

@Repository
public abstract class TicketDB {

    /**
     * Atomically reserves {@code quantity} tickets against an event's remaining
     * inventory and issues them to {@code ownerId}. Must never issue more
     * tickets than an event has capacity for, even when called concurrently
     * by many threads/requests for the same event.
     */
    public abstract TicketReservationResult reserveTickets(UUID eventId, UUID ownerId, int quantity, Double price);

    public abstract Optional<List<Ticket>> getTicketsForEvent(UUID eventId);

    public abstract boolean transferTicket(UUID ticketId, UUID fromUserId, UUID toUserId);

    public abstract Optional<Ticket> validateTicket(UUID ticketId, String secret);
}
