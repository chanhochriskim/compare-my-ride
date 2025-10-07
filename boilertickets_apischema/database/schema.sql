-- ===========================
-- HOW TO RUN & TEST
-- ===========================
-- for chris: flutter emulators --> pick lite, (save more memory)
-- 1. Make sure PostgreSQL is running.
-- 2. Open a terminal in this directory:
--     cd /Users/chriskim/Desktop/boilertickets/boilertickets_apischema/database
-- 3. Run the schema to reset & seed data:
--     psql -d boilertickets_db -f schema.sql
-- 4. Verify in psql:
--     psql -d boilertickets_db
--     SELECT * FROM users;
--     SELECT * FROM friendships;
/* 5. Example query: show Chris’s friends (ben should be popped up)
     SELECT u.username
     FROM friendships f
     JOIN users u ON f.friend_id = u.user_id
     WHERE f.user_id = (SELECT user_id FROM users WHERE username = 'chris');
     */
-- ===========================
/* flow chart (for my own understanding)
PostgreSQL (users + friendships)
   ↓
FastAPI backend (API endpoint to fetch Chris's friends) --> for testing, assuming my user_id = 1
   ↓
Flutter app (ProfilePage → calls API → shows friend names)

current:
schema.sql → creates dummy users + friendships
FastAPI /friends/{username} → correctly queries DB
Response → { "username": "chris", "friends": ["ben"] }
*/
-- =====================================================

-- dummy reset ones: clear up existing tables if they exist (to avoid conflicts)
DROP TABLE IF EXISTS friendships CASCADE;
DROP TABLE IF EXISTS users CASCADE;


-- create users table
CREATE EXTENSION IF NOT EXISTS "uuid-ossp"; 
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username TEXT UNIQUE NOT NULL,
    firstName VARCHAR(256) NOT NULL,
    lastName VARCHAR(256) NOT NULL,
    email TEXT UNIQUE,
    password_hash BYTEA,
    passwordsalt BYTEA,
    created_at TIMESTAMP DEFAULT NOW()
);


-- create friendships table
CREATE TABLE friendships (
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    friend_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    status TEXT DEFAULT 'accepted',
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, friend_id)
);

-- dummy user insertion for testing
INSERT INTO users (username, firstName, lastName, email)
VALUES
('chris', 'Chris', 'Kim', 'chris@example.com'),
('ben', 'Ben', 'Kaplan', 'ben@example.com'),
('minh', 'Minh', 'Tran', 'minh@example.com'),
('rob', 'Robert', 'Song', 'rob@example.com');


-- insert dummy friendships (Chris <-- --> Ben)
INSERT INTO friendships (user_id, friend_id)
VALUES
(
  (SELECT user_id FROM users WHERE username = 'chris'),
  (SELECT user_id FROM users WHERE username = 'ben')
),
(
  (SELECT user_id FROM users WHERE username = 'ben'),
  (SELECT user_id FROM users WHERE username = 'chris')
);

