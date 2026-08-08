-- Depends on events.sql and user.sql having already been run (event_id / owner_id
-- foreign keys below point at those tables).
DROP TABLE IF EXISTS tickets CASCADE;

CREATE TABLE tickets (
    ticket_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    owner_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    secret UUID NOT NULL DEFAULT uuid_generate_v4(),
    price NUMERIC(10, 2),
    status TEXT NOT NULL DEFAULT 'valid', -- valid | transferred | used
    purchased_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_tickets_event_id ON tickets (event_id);
CREATE INDEX idx_tickets_owner_id ON tickets (owner_id);

-- Belt-and-suspenders: even if application code ever skipped the
-- SELECT ... FOR UPDATE guard in TicketDBPostgres, the database itself
-- refuses to let an event's remaining-ticket counter go negative.
ALTER TABLE events
    ADD CONSTRAINT chk_internal_ticket_count_nonnegative
    CHECK (internal_ticket_count >= 0);
