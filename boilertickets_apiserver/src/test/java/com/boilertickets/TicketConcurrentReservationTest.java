package com.boilertickets;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicInteger;

import org.junit.jupiter.api.Test;

import com.boilertickets.tickets.TicketDB;
import com.boilertickets.tickets.TicketDBPostgres;
import com.boilertickets.tickets.model.TicketReservationResult;

/**
 * Reproduces the "many people click buy on the last few tickets at once" race
 * and asserts the reservation logic never oversells. Requires a local
 * Postgres with the schema from database/init (including tickets.sql)
 * loaded, and PGDATABASE/PGUSER/PGPASSWORD exported - see docs/TICKET_RESERVATIONS.md.
 */
class TicketConcurrentReservationTest {

    private static final int TOTAL_CAPACITY = 10;
    private static final int CONCURRENT_BUYERS = 40;

    private static Connection rawConnection() throws Exception {
        String url = "jdbc:postgresql://localhost:5432/" + System.getenv("PGDATABASE");
        return DriverManager.getConnection(url, System.getenv("PGUSER"), System.getenv("PGPASSWORD"));
    }

    @Test
    void concurrentPurchasesNeverExceedEventCapacity() throws Exception {
        UUID hostId = UUID.randomUUID();
        UUID eventId;

        try (Connection conn = rawConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO users (user_id, username, firstname, lastname) VALUES (?, ?, 'Test', 'Host')")) {
                ps.setObject(1, hostId);
                ps.setString(2, "concurrency-test-host-" + hostId);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO events (event_name, event_date, host_id, organizer_id, isPrivate, internal_ticket_count) "
                        + "VALUES ('Concurrency Test Event', NOW() + INTERVAL '7 days', ?, ?, false, ?) RETURNING event_id")) {
                ps.setObject(1, hostId);
                ps.setObject(2, hostId);
                ps.setInt(3, TOTAL_CAPACITY);
                try (ResultSet rs = ps.executeQuery()) {
                    rs.next();
                    eventId = (UUID) rs.getObject("event_id");
                }
            }
        }

        TicketDB ticketDB = TicketDBPostgres.getInstance().get();
        ExecutorService pool = Executors.newFixedThreadPool(CONCURRENT_BUYERS);
        CountDownLatch startingGun = new CountDownLatch(1);
        AtomicInteger confirmed = new AtomicInteger();
        AtomicInteger soldOut = new AtomicInteger();

        try {
            List<java.util.concurrent.Future<?>> futures = new java.util.ArrayList<>();
            for (int i = 0; i < CONCURRENT_BUYERS; i++) {
                futures.add(pool.submit(() -> {
                    try {
                        startingGun.await();
                    } catch (InterruptedException ignored) {
                        Thread.currentThread().interrupt();
                    }
                    // Reusing hostId as the buyer for every thread keeps the test focused on
                    // the inventory race itself (no need to seed dozens of FK'd user rows);
                    // ticket identity isn't what's under test here, the shared counter is.
                    TicketReservationResult result = ticketDB.reserveTickets(eventId, hostId, 1, 25.0);
                    if (result.getStatus() == TicketReservationResult.Status.CONFIRMED) {
                        confirmed.incrementAndGet();
                    } else if (result.getStatus() == TicketReservationResult.Status.SOLD_OUT) {
                        soldOut.incrementAndGet();
                    }
                }));
            }

            // Release every thread at (roughly) the same instant to maximize contention.
            startingGun.countDown();
            for (java.util.concurrent.Future<?> f : futures) {
                f.get();
            }

            assertEquals(TOTAL_CAPACITY, confirmed.get(), "exactly capacity-many purchases should succeed");
            assertEquals(CONCURRENT_BUYERS - TOTAL_CAPACITY, soldOut.get(), "the rest should be told sold out, not overbooked");

            try (Connection conn = rawConnection()) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT internal_ticket_count FROM events WHERE event_id = ?")) {
                    ps.setObject(1, eventId);
                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        assertEquals(0, rs.getInt("internal_ticket_count"), "inventory must never go negative");
                    }
                }
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT COUNT(*) AS n FROM tickets WHERE event_id = ?")) {
                    ps.setObject(1, eventId);
                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        assertEquals(TOTAL_CAPACITY, rs.getInt("n"), "issued ticket rows must match capacity, not requests");
                    }
                }
            }
        } finally {
            pool.shutdownNow();
            try (Connection conn = rawConnection()) {
                try (PreparedStatement ps = conn.prepareStatement("DELETE FROM events WHERE event_id = ?")) {
                    ps.setObject(1, eventId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = conn.prepareStatement("DELETE FROM users WHERE user_id = ?")) {
                    ps.setObject(1, hostId);
                    ps.executeUpdate();
                }
            }
        }
    }
}
