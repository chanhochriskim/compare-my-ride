DROP table if EXISTS notifications;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE notifications(
    notification_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    send_time TIMESTAMP NOT NULL,
    event_id UUID REFERENCES events(event_id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    message TEXT DEFAULT 'open the BoilerTickets app'
);

CREATE OR REPLACE FUNCTION notify_followers_on_event_creation()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO notifications (send_time, event_id, user_id, message)
    SELECT
        NOW(),
        NEW.event_id,
        f.user_id,
        'A user you follow created an event'
    FROM friendships f
    WHERE f.friend_id = NEW.host_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS event_creation_notification_trigger ON events;
CREATE TRIGGER event_creation_notification_trigger
    AFTER INSERT ON events
    FOR EACH ROW
    EXECUTE FUNCTION notify_followers_on_event_creation();

CREATE OR REPLACE FUNCTION notify_on_low_availability()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.internal_ticket_count < 10 AND OLD.internal_ticket_count >= 10 THEN
        INSERT INTO notifications (send_time, event_id, user_id, message)
        SELECT
            NOW(),
            NEW.event_id,
            i.user_id,
            'An event you''re interested in has low ticket availability'
        FROM interested_in_event i
        WHERE i.event_id = NEW.event_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS low_availability_notification_trigger ON events;
CREATE TRIGGER low_availability_notification_trigger
    AFTER UPDATE ON events
    FOR EACH ROW
    EXECUTE FUNCTION notify_on_low_availability();

CREATE OR REPLACE FUNCTION notify_on_price_change()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.minimum_price != OLD.minimum_price THEN
        INSERT INTO notifications (send_time, event_id, user_id, message)
        SELECT
            NOW(),
            NEW.event_id,
            i.user_id,
            "The minimum ticket price of an event you're interested in has changed"
        FROM interested_in_event i
        WHERE i.event_id = NEW.event_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS price_change_notification_trigger ON events;
CREATE TRIGGER price_change_notification_trigger
    AFTER UPDATE ON events
    FOR EACH ROW
    EXECUTE FUNCTION notify_on_price_change()