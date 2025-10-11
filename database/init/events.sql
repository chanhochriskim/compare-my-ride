DROP TABLE IF EXISTS events CASCADE;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE TABLE events (
    event_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_name TEXT NOT NULL,
    event_date TIMESTAMP NOT NULL,
    external_event_utl TEXT,
    location geometry,
    description TEXT,
    created_at TIMESTAMP DEFAULT NOW()
)