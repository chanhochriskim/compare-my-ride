-- Dummy users for testing social features. Password: 'Googlele'
insert into users(account_verified, user_id, username, firstName, lastName, email, password_hash, password_salt) values
(true, '11111111-1111-1111-1111-111111111111', 'chrisEvans', 'Chris', 'Evans', 'chrisEvans@gmail.com', '\x243261243130242e64624a493670334b713966594853796c356547732e666748424a4a6338766d7941656d39587a5a41343538646a794e4469757547', '\x99b398b4e92d41ee953bb3b10bbe9050'),
(true, '22222222-2222-2222-2222-222222222222', 'benAdmin', 'Ben', 'Admin', 'benAdmin@gmail.com', '\x243261243130242e64624a493670334b713966594853796c356547732e666748424a4a6338766d7941656d39587a5a41343538646a794e4469757547', '\x99b398b4e92d41ee953bb3b10bbe9050'),
(true, '33333333-3333-3333-3333-333333333333', 'tmccabe', 'Thomas', 'McCabe', 'tmccabe@example.com', '\x243261243130242e64624a493670334b713966594853796c356547732e666748424a4a6338766d7941656d39587a5a41343538646a794e4469757547', '\x99b398b4e92d41ee953bb3b10bbe9050'),
(true, '44444444-4444-4444-4444-444444444444', 'mv3', 'm', 'v3', 'mv3@boilertickets.com', '\x243261243130242e64624a493670334b713966594853796c356547732e666748424a4a6338766d7941656d39587a5a41343538646a794e4469757547', '\x99b398b4e92d41ee953bb3b10bbe9050') 
on conflict do nothing;


UPDATE users SET phone_number = '1234567890' WHERE username = 'chrisEvans';
UPDATE users SET phone_number = '0987654321' WHERE username = 'benAdmin';
UPDATE users SET phone_number = '1111111111' WHERE username = 'tmccabe';
UPDATE users SET phone_number = '2222222222' WHERE username = 'mv3';

insert into friendships(user_id, friend_id, status) values
('11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', 'accepted'),
('22222222-2222-2222-2222-222222222222', '11111111-1111-1111-1111-111111111111', 'accepted')
on conflict do nothing;

insert into events(event_id, event_name, description, event_date, latitude, longitude, host_id, organizer_id, isprivate, internal_ticket_count, minimum_price) values
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Concert in the Park', 'A fun outdoor concert.', '2026-12-15 18:00:00', 40.7128, -74.0060, '11111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', false, 100, 20.00),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Private Gala', 'An exclusive private event.', '2026-11-20 20:00:00', 34.0522, -118.2437, '11111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', FALSE, 50, 100.00)
on conflict do nothing;

insert into events(event_name, description, event_date, latitude, longitude, host_id, organizer_id, isprivate, internal_ticket_count, minimum_price) values
('Local lafayette event', 'Lots of family fun', '2026-3-20 18:00:00', 40.424758, -86.910598, '11111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', false, 100, 20.00),
('Mackey going crazy', 'party in the 307 tn', '2026-2-2 18:00:00', 40.424758, -86.910598, '11111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', false, 100, 20.00),
('Private party at tommys', 'freakshow pull up if you dare', '2025-12-2 18:00:00', 40.424758, -86.910598, '22222222-2222-2222-2222-222222222222', '22222222-2222-2222-2222-222222222222', true, 100, 20.00)
on conflict do nothing;

insert into will_attend_events(user_id, event_id, rsvp_status, expires_at) values
('11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'attending', '2028-12-14 18:00:00'),
('22222222-2222-2222-2222-222222222222', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'attending', '2028-11-19 20:00:00');

insert into event_searches(user_id, search_query, latitude, longitude, search_radius_meters, start_date, end_date, saved) values
('11111111-1111-1111-1111-111111111111', 'concert', 40.7128, -74.0060, 5000, '2026-12-01 00:00:00', '2026-12-31 23:59:59', FALSE),
('11111111-1111-1111-1111-111111111111', 'gala', 34.0522, -118.2437, 10000, '2026-11-01 00:00:00', '2026-11-30 23:59:59', false),
('11111111-1111-1111-1111-111111111111', 'festival', 41.8781, -87.6298, 8000, '2026-10-01 00:00:00', '2026-10-31 23:59:59', TRUE)
on conflict do nothing;
-- ('22222222-2222-2222-2222-222222222222', 'conference', 37.7749, -122.4194, 7000, '2026-09-01 00:00:00', '2026-09-30 23:59:59', false);


insert into events(event_id, event_name, description, event_date, latitude, longitude, host_id, organizer_id, isprivate, internal_ticket_count, minimum_price) values
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Concert in the Park', 'A fun outdoor concert.', '2026-12-15 18:00:00', 40.7128, -74.0060, 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', false, 100, 20.00),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Private Gala', 'An exclusive private event.', '2026-11-20 20:00:00', 34.0522, -118.2437, 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', FALSE, 50, 100.00) 
on conflict do nothing;

insert into will_attend_events(user_id, event_id, rsvp_status, expires_at) values
('11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'attending', '2028-12-14 18:00:00'),
('22222222-2222-2222-2222-222222222222', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'attending', '2028-11-19 20:00:00') 
on CONFLICT do nothing;

insert into event_searches(user_id, search_query, latitude, longitude, search_radius_meters, start_date, end_date, saved) values
('11111111-1111-1111-1111-111111111111', 'concert', 40.7128, -74.0060, 5000, '2026-12-01 00:00:00', '2026-12-31 23:59:59', FALSE),
('11111111-1111-1111-1111-111111111111', 'gala', 34.0522, -118.2437, 10000, '2026-11-01 00:00:00', '2026-11-30 23:59:59', false),
('11111111-1111-1111-1111-111111111111', 'festival', 41.8781, -87.6298, 8000, '2026-10-01 00:00:00', '2026-10-31 23:59:59', TRUE);
-- ('22222222-2222-2222-2222-222222222222', 'conference', 37.7749, -122.4194, 7000, '2026-09-01 00:00:00', '2026-09-30 23:59:59', false);

insert into chats(user_id_1, user_id_2) values
('11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222'),
('22222222-2222-2222-2222-222222222222', '11111111-1111-1111-1111-111111111111');

insert into messages(message, chat_id) values
('Hello, how are you?', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'),
('I am good, thank you!', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
