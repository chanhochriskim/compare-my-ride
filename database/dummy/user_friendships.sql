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

