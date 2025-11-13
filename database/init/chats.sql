CREATE table chats (
    
    user_id_1 UUID REFERENCES users(user_id) on delete CASCADE,
    user_id_2 UUID REFERENCES users(user_id) on delete CASCADE,
)

CREATE UNIQUE INDEX chat_bidirectional on chats (
    GREATEST(user_id_1, user_id_2),
    LEAST(user_id_1, user_id_2)
)

create table messages (
    user_id_1 UUID,
    user_id_2 UUID,
    message text,
    created_at TIMESTAMP DEFAULT NOW(),
    from_user UUID,
    PRIMARY KEY (user_id_1, user_id_2),
    FOREIGN KEY (user_id_1, user_id_2) REFERENCES chats (user_id_1, user_id_2)
)