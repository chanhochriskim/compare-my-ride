package com.boilertickets.tickets;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.springframework.stereotype.Repository;

import com.boilertickets.tickets.model.Ticket;
import com.boilertickets.tickets.model.TicketReservationResult;

@Repository
public class TicketDBPostgres extends TicketDB {

    Logger l = org.slf4j.LoggerFactory.getLogger(TicketDBPostgres.class);
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");

    // One intrinsic lock per event, held only for the duration of a single
    // reservation attempt. This is a same-JVM fast path ONLY: it stops threads
    // inside this process from opening a transaction/row lock they already know
    // will block, avoiding wasted DB round trips under contention. It cannot
    // coordinate across separate app instances or connection pools - the
    // SELECT ... FOR UPDATE below is what actually guarantees correctness there.
    private static final ConcurrentHashMap<UUID, Object> eventLocks = new ConcurrentHashMap<>();

    private static final String lock_event_row =
        "SELECT internal_ticket_count FROM events WHERE event_id = ? FOR UPDATE";
    private static final String decrement_ticket_count =
        "UPDATE events SET internal_ticket_count = internal_ticket_count - ? WHERE event_id = ?";
    private static final String insert_ticket =
        "INSERT INTO tickets (event_id, owner_id, price) VALUES (?, ?, ?) RETURNING ticket_id, secret";
    private static final String get_tickets_for_event =
        "SELECT ticket_id, event_id, owner_id, secret FROM tickets WHERE event_id = ?";
    private static final String transfer_ticket =
        "UPDATE tickets SET owner_id = ?, status = 'transferred' WHERE ticket_id = ? AND owner_id = ?";
    private static final String get_ticket_by_id_and_secret =
        "SELECT ticket_id, event_id, owner_id, secret FROM tickets WHERE ticket_id = ? AND secret = ?::uuid";
    private static final String mark_ticket_used =
        "UPDATE tickets SET status = 'used' WHERE ticket_id = ?";

    private static TicketDBPostgres instance = null;

    public static Optional<TicketDB> getInstance() {
        if (instance == null) {
            instance = new TicketDBPostgres();
        }
        return Optional.of(instance);
    }

    private static Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    private static Object lockFor(UUID eventId) {
        return eventLocks.computeIfAbsent(eventId, id -> new Object());
    }

    @Override
    public TicketReservationResult reserveTickets(UUID eventId, UUID ownerId, int quantity, Double price) {
        if (quantity < 1) {
            return TicketReservationResult.error();
        }

        // In-process fast path, see eventLocks javadoc above.
        synchronized (lockFor(eventId)) {
            try (Connection conn = getConnection()) {
                conn.setAutoCommit(false);
                try {
                    Integer remaining = null;
                    try (PreparedStatement lockStmt = conn.prepareStatement(lock_event_row)) {
                        lockStmt.setObject(1, eventId);
                        // FOR UPDATE blocks here until any other transaction
                        // holding this event's row lock commits/rolls back, so
                        // we always read the true up-to-date remaining count -
                        // this is what actually prevents overselling.
                        try (ResultSet rs = lockStmt.executeQuery()) {
                            if (rs.next()) {
                                remaining = rs.getInt("internal_ticket_count");
                            }
                        }
                    }

                    if (remaining == null) {
                        conn.rollback();
                        l.warn("Reserve failed: event {} does not exist", eventId);
                        return TicketReservationResult.eventNotFound();
                    }

                    if (remaining < quantity) {
                        conn.rollback();
                        l.info("Event {} sold out: requested {}, only {} remaining", eventId, quantity, remaining);
                        return TicketReservationResult.soldOut();
                    }

                    try (PreparedStatement decStmt = conn.prepareStatement(decrement_ticket_count)) {
                        decStmt.setInt(1, quantity);
                        decStmt.setObject(2, eventId);
                        decStmt.executeUpdate();
                    }

                    List<Ticket> issued = new ArrayList<>();
                    try (PreparedStatement insertStmt = conn.prepareStatement(insert_ticket)) {
                        for (int i = 0; i < quantity; i++) {
                            insertStmt.setObject(1, eventId);
                            insertStmt.setObject(2, ownerId);
                            if (price != null) {
                                insertStmt.setDouble(3, price);
                            } else {
                                insertStmt.setNull(3, Types.NUMERIC);
                            }
                            try (ResultSet rs = insertStmt.executeQuery()) {
                                if (rs.next()) {
                                    issued.add(new Ticket(
                                        (UUID) rs.getObject("ticket_id"),
                                        eventId,
                                        ownerId,
                                        rs.getObject("secret").toString()));
                                }
                            }
                        }
                    }

                    conn.commit();
                    l.info("Reserved {} ticket(s) for event {} to user {}", quantity, eventId, ownerId);
                    return TicketReservationResult.confirmed(issued);
                } catch (SQLException e) {
                    conn.rollback();
                    l.error("Error reserving tickets for event {}: {}", eventId, e.getMessage());
                    return TicketReservationResult.error();
                }
            } catch (SQLException e) {
                l.error("Error obtaining connection while reserving tickets for event {}: {}", eventId, e.getMessage());
                return TicketReservationResult.error();
            }
        }
    }

    @Override
    public Optional<List<Ticket>> getTicketsForEvent(UUID eventId) {
        List<Ticket> tickets = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(get_tickets_for_event)) {
            pstmt.setObject(1, eventId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    tickets.add(new Ticket(
                        (UUID) rs.getObject("ticket_id"),
                        (UUID) rs.getObject("event_id"),
                        (UUID) rs.getObject("owner_id"),
                        rs.getObject("secret").toString()));
                }
            }
            return Optional.of(tickets);
        } catch (SQLException e) {
            l.error("Error fetching tickets for event {}: {}", eventId, e.getMessage());
            return Optional.empty();
        }
    }

    @Override
    public boolean transferTicket(UUID ticketId, UUID fromUserId, UUID toUserId) {
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(transfer_ticket)) {
            pstmt.setObject(1, toUserId);
            pstmt.setObject(2, ticketId);
            pstmt.setObject(3, fromUserId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            l.error("Error transferring ticket {}: {}", ticketId, e.getMessage());
            return false;
        }
    }

    @Override
    public Optional<Ticket> validateTicket(UUID ticketId, String secret) {
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(get_ticket_by_id_and_secret)) {
            pstmt.setObject(1, ticketId);
            pstmt.setString(2, secret);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (!rs.next()) {
                    return Optional.empty();
                }
                Ticket ticket = new Ticket(
                    (UUID) rs.getObject("ticket_id"),
                    (UUID) rs.getObject("event_id"),
                    (UUID) rs.getObject("owner_id"),
                    rs.getObject("secret").toString());

                try (PreparedStatement used = conn.prepareStatement(mark_ticket_used)) {
                    used.setObject(1, ticketId);
                    used.executeUpdate();
                }
                return Optional.of(ticket);
            }
        } catch (SQLException e) {
            l.error("Error validating ticket {}: {}", ticketId, e.getMessage());
            return Optional.empty();
        }
    }
}
