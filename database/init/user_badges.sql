DROP TABLE IF EXISTS user_badges CASCADE;

CREATE TABLE user_badges (
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    badge_name TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, badge_name)
);
