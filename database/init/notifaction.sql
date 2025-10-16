DROP table if EXISTS notifications;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE notifications(
    send_time TIMESTAMP NOT NULL,
    event_id UUID REFERENCES events(event_id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    message TEXT DEFAULT 'open the BoilerTickets app'
);