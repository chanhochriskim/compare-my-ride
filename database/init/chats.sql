drop table if exists messages;
Drop table if exists chats;

CREATE table chats (
    user_id_1 UUID REFERENCES users(user_id) on delete CASCADE,
    user_id_2 UUID REFERENCES users(user_id) on delete CASCADE,
    chat_id  UUID PRIMARY KEY DEFAULT uuid_generate_v4()
);

CREATE UNIQUE INDEX chat_bidirectional on chats (
    GREATEST(user_id_1, user_id_2),
    LEAST(user_id_1, user_id_2)
);

create table messages (
    -- no need to on delete cascade users directly, as chats will cascade
    sender_id UUID,
    reciever_id UUID,
    message text,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (chat_id, created_at),
    chat_id UUID references chats(chat_id) on delete cascade
);

-- delete from chats;
-- insert into chats (user_id_1, user_id_2) values (LEAST('11111111-1111-1111-1111-111111111111'::UUID, '33333333-3333-3333-3333-333333333333'::UUID), GREATEST('11111111-1111-1111-1111-111111111111'::UUID, '33333333-3333-3333-3333-333333333333'::UUID)),
-- (LEAST('11111111-1111-1111-1111-111111111111'::UUID, '22222222-2222-2222-2222-222222222222'::UUID), GREATEST('11111111-1111-1111-1111-111111111111'::UUID, '22222222-2222-2222-2222-222222222222'::UUID)) returning user_id_1, user_id_2, chat_id
-- select * from chats where user_id_1 = ('11111111-1111-1111-1111-111111111111'::UUID) or user_id_2 = ('11111111-1111-1111-1111-111111111111'::UUID)
-- select * from chats where user_id_1 = GREATEST('11111111-1111-1111-1111-111111111111'::UUID, '22222222-2222-2222-2222-222222222222'::UUID) and user_id_2 = LEAST('11111111-1111-1111-1111-111111111111'::UUID, '22222222-2222-2222-2222-222222222222'::UUID)
-- select * from messages where chat_id = ('11111111-1111-1111-1111-111111111111'::UUID) order by created_at desc
-- select * from will_attend_events where event_id = '';
-- select user_id from will_attend_events where event_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'