
DROP TABLE IF EXISTS attended_events CASCADE;

CREATE TABLE attended_events (
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    event_id UUID REFERENCES events(event_id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, event_id)
);

CREATE OR REPLACE FUNCTION check_event_occurred()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT (SELECT occurred FROM events WHERE event_id = NEW.event_id) THEN
        RAISE EXCEPTION 'Cannot add a non-occurred event to attended_events';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_event_occurred
    BEFORE INSERT ON attended_events
    FOR EACH ROW
    EXECUTE FUNCTION check_event_occurred();
