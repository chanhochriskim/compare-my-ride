package com.boilertickets.tickets;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.boilertickets.Util;
import com.boilertickets.model.User;
import com.boilertickets.tickets.model.Ticket;
import com.boilertickets.tickets.model.TicketCreateRequest;
import com.boilertickets.tickets.model.TicketReservationResult;
import com.boilertickets.tickets.model.TicketTransferRequest;
import com.boilertickets.tickets.model.TicketValidateRequest;

import jakarta.validation.Valid;

@RestController
public class TicketsApi {

    Logger l = LoggerFactory.getLogger(TicketsApi.class);
    private static final TicketDB ticketDB = TicketDBPostgres.getInstance().orElse(null);

    @PostMapping("/events/{eventId}/tickets")
    public ResponseEntity<List<Ticket>> reserveTickets(@PathVariable UUID eventId,
                                                        @Valid @RequestBody TicketCreateRequest body) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user attempting to reserve tickets for event {}", eventId);
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        if (ticketDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
        if (body.getQuantity() == null || body.getQuantity() < 1) {
            return ResponseEntity.badRequest().build();
        }

        UUID ownerId = opUser.get().getUserId();
        TicketReservationResult result = ticketDB.reserveTickets(eventId, ownerId, body.getQuantity(), body.getPrice());

        switch (result.getStatus()) {
            case CONFIRMED:
                return ResponseEntity.status(HttpStatus.CREATED).body(result.getTickets());
            case SOLD_OUT:
                l.info("Event {} sold out for user {}", eventId, ownerId);
                return ResponseEntity.status(HttpStatus.CONFLICT).build();
            case EVENT_NOT_FOUND:
                return ResponseEntity.notFound().build();
            default:
                return ResponseEntity.internalServerError().build();
        }
    }

    @GetMapping("/events/{eventId}/tickets")
    public ResponseEntity<List<Ticket>> getTicketOfferings(@PathVariable UUID eventId) {
        if (ticketDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
        return ticketDB.getTicketsForEvent(eventId)
                        .map(ResponseEntity::ok)
                        .orElse(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build());
    }

    @PostMapping("/tickets/{ticketId}/transfer")
    public ResponseEntity<Void> transferTicket(@PathVariable UUID ticketId,
                                                @Valid @RequestBody TicketTransferRequest body) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user attempting to transfer ticket {}", ticketId);
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        if (ticketDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }

        boolean transferred = ticketDB.transferTicket(ticketId, opUser.get().getUserId(), body.getToUserId());
        return transferred ? ResponseEntity.ok().build() : ResponseEntity.status(HttpStatus.FORBIDDEN).build();
    }

    @PostMapping("/tickets/{ticketId}/validate")
    public ResponseEntity<Ticket> validateTicket(@PathVariable UUID ticketId,
                                                  @Valid @RequestBody TicketValidateRequest body) {
        if (ticketDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
        return ticketDB.validateTicket(ticketId, body.getSecret())
                        .map(ResponseEntity::ok)
                        .orElse(ResponseEntity.status(HttpStatus.UNAUTHORIZED).build());
    }
}
