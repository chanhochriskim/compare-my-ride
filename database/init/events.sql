DROP TABLE IF EXISTS events CASCADE;
DROP TABLE IF EXISTS will_attend_events CASCADE;
DROP FUNCTION IF EXISTS expire_attended_events();
DROP TRIGGER IF EXISTS expire_attended_events_trigger ON will_attend_events;
DROP TABLE IF EXISTS interested_in_event CASCADE;


CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE TABLE events (
    event_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_name TEXT NOT NULL,
    description TEXT,
    event_date TIMESTAMP NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    location_geography geography(POINT, 4326) generated always as (ST_SetSRID(ST_MakePoint(latitude, longitude), 4326)) stored,
    event_urls TEXT[],
    host_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    organizer_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    isPrivate boolean NOT NULL,
    internal_ticket_count INTEGER DEFAULT 0,
    internal_offerings JSONB,
    external_offerings JSONB,
    is_canceled BOOLEAN DEFAULT FALSE,
    minimum_price DOUBLE PRECISION,
    created_at TIMESTAMP DEFAULT NOW(),
    occurred BOOLEAN DEFAULT false,
    popularity INTEGER DEFAULT 0
);

CREATE TABLE event_searches (
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    search_query TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    search_radius_meters INTEGER,
    start_date TIMESTAMP,
    end_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    saved BOOLEAN DEFAULT FALSE,
    PRIMARY KEY(user_id, created_at)
);

CREATE OR REPLACE FUNCTION delete_oldest_unsaved_event_search_from_user() RETURNS TRIGGER AS 
$$
BEGIN
    Delete from event_searches
    WHERE saved = FALSE and created_at < Now() - INTERVAL '1 month';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_delete_oldest_unsaved_event_search
BEFORE INSERT ON event_searches
FOR EACH ROW
EXECUTE FUNCTION delete_oldest_unsaved_event_search_from_user();

Create table will_attend_events (
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    event_id UUID REFERENCES events(event_id) ON DELETE CASCADE,
    rsvp_status TEXT DEFAULT 'attending',
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, event_id)
);


-- this table is where we store who is able to attend private events
-- aka if a user is allowed to attend a private event, they will be shown
-- as interested in this table
Create table interested_in_event (
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    event_id UUID REFERENCES events(event_id) ON DELETE CASCADE,
    rsvp_status TEXT DEFAULT 'interested',
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, event_id)
);

CREATE FUNCTION expire_attended_events() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
        BEGIN
        DELETE FROM will_attend_events WHERE expires_at < NOW() + INTERVAL '1 minute';
        RETURN NEW;
        END;
    $$;

CREATE TRIGGER expire_attended_events_trigger
    AFTER INSERT ON events
    EXECUTE FUNCTION expire_attended_events();

DROP FUNCTION IF EXISTS mark_occurred_events() CASCADE;
CREATE OR REPLACE FUNCTION mark_occurred_events() -- also fills out attended_events
RETURNS TRIGGER AS $$
BEGIN
    WITH updated_events AS (
        UPDATE events
        SET occurred = true
        WHERE event_date < NOW() AND occurred = false
        RETURNING event_id
    )
    INSERT INTO attended_events (user_id, event_id)
    SELECT w.user_id, ue.event_id
    FROM will_attend_events w
    JOIN updated_events ue ON w.event_id = ue.event_id
    ON CONFLICT (user_id, event_id) DO NOTHING;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_mark_occurred_events
    AFTER INSERT ON will_attend_events
    FOR EACH STATEMENT
    EXECUTE FUNCTION mark_occurred_events();
