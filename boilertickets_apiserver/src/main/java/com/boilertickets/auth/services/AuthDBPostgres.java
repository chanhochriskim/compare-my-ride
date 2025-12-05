package com.boilertickets.auth.services;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;
import java.util.stream.StreamSupport;

import org.slf4j.Logger;
import org.springframework.stereotype.Repository;

import com.boilertickets.model.Session;
import com.boilertickets.model.User;

@Repository
public class AuthDBPostgres implements AuthDBConn {
    private static final Logger logger = org.slf4j.LoggerFactory.getLogger(AuthDBPostgres.class);
    private static String url = "jdbc:postgresql://localhost:5432";
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");
    private static String database = System.getenv("PGDATABASE");

    static private Connection conn = null;

    private static final String delete_user_by_id = "DELETE FROM users WHERE account_verified AND user_id = ?::UUID;";
    private static final String get_user_by_id = "Select * FROM users WHERE account_verified AND user_id = %s;";
    private static final String get_user_by_email = "Select * FROM users WHERE account_verified AND email = '%s';";
    private static final String get_user_by_username = "Select * FROM users WHERE account_verified AND username = %s;";
    private static final String get_all_users = "SELECT * FROM users WHERE account_verified;";
    private static final String get_num_users = "SELECT COUNT(*) FROM users;";
    private static final String get_user_creation_time = "select created_at from users where user_id = ?";
    // NOTE: Assumes phone_number column has been added to the users table
    private static final String put_user = "INSERT INTO users (account_verified, username, firstName, lastName, email, phone_number, password_hash, password_salt) VALUES (?, ?, ?, ?, ?, ?, ?, ?);";
    private static final String verify_user_by_token = "UPDATE users SET account_verified = TRUE WHERE password_hash = ?;";
    ConcurrentHashMap<UUID, Session> sessionTable;

    public AuthDBPostgres() {
        sessionTable = new ConcurrentHashMap<>();
    }

    /**
     * Used publicly for debugging and testing purposes.
     *
     * @return Optional Direct sql connection to the database
     */
    static public Optional<Connection> getConnection() {
        if (conn == null) {
            try {
                String dburl = url + "/" + database;
                conn = DriverManager.getConnection(dburl, user, password);
            } catch (SQLException e) {
                logger.error("Error getting DB connection", e.getMessage());
                return Optional.empty();
            }
        }
        return Optional.of(conn);
    }

    @Override
    public <S extends User> S save(S entity) {
        try {
            putUser(entity);
        } catch (Exception e) {
            logger.error("Error saving user", e.getMessage());
        }
        return entity;
    }

    @Override
    public <S extends User> Iterable<S> saveAll(Iterable<S> entities) {
        entities.spliterator().forEachRemaining(entity -> {
            try {
                putUser(entity);
            } catch (Exception e) {
                logger.error("Error saving user", e.getMessage());

            }
        });
        return entities;
    }

    @Override
    public Optional<User> findById(UUID id) {
        return getUserById(id);

    }

    @Override
    public boolean existsById(UUID id) {
        Optional<User> u = getUserById(id);
        return !(u.isEmpty() || u.get() == null);
    }

    @Override
    public Iterable<User> findAll() {
        ArrayList<User> list = null;
        if (getConnection().isPresent()) {
            try {

                ResultSet results = getConnection().get().createStatement().executeQuery(get_all_users);
                list = new ArrayList<>();
                while (results.next()) {
                    list.add(new User(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                list = new ArrayList<>();
            }
        }
        return list;
    }

    @Override
    public Iterable<User> findAllById(Iterable<UUID> ids) {
        return StreamSupport.stream(ids.spliterator(), false)
                            .map(this::getUserById)
                            .filter(Optional::isPresent)
                            .map(Optional::get)
                            .collect(Collectors.toList());
    }

    @Override
    public long count() {
        ResultSet results = getConnection().map(conn -> {
            try {
                return conn.createStatement().executeQuery(get_num_users);
            } catch (SQLException e) {
                e.printStackTrace();
                return null;
            }
        }).orElse(null);
        if (results == null) {
            return 0;
        } else {
            try {
                if (results.next()) {
                    return results.getLong(1);
                } else {
                    return 0;
                }
            } catch (SQLException e) {
                e.printStackTrace();
                return 0;
            }
        }
    }

    @Override
    public void deleteById(UUID id) {
        Optional<Connection> opConn = getConnection();
        try {
            if (opConn.isPresent()) {
                Connection localConn = opConn.get();

                PreparedStatement stmt = localConn.prepareStatement(delete_user_by_id);
                stmt.setObject(1, id);
                stmt.executeUpdate();
            }
        } catch (SQLException e) {
            logger.error("Error deleting user: {}", e.getMessage());
        }

    }

    @Override
    public void delete(User entity) {
        deleteById(entity.getUserId());
    }

    @Override
    public void deleteAllById(Iterable<? extends UUID> ids) {
        StreamSupport.stream(ids.spliterator(), false)
                     .forEach(id -> deleteById(id));
    }

    @Override
    public void deleteAll(Iterable<? extends User> entities) {
        StreamSupport.stream(entities.spliterator(), false)
                     .forEach(user -> deleteById(user.getUserId()));
    }

    @Override
    public void deleteAll() {
        throw new UnsupportedOperationException("Unimplemented method 'deleteAll'");
    }

    @Override
    public Optional<User> getUserByEmail(String email) {
        return getConnection().map(conn -> {
            try {
                ResultSet results = conn.createStatement().executeQuery(String.format(get_user_by_email, email));
                if (results.next()) {
                    return Optional.of(new User(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                return Optional.<User>empty();
            }
            return Optional.<User>empty();
        }).orElse(Optional.<User>empty());
    }

    @Override
    public Optional<User> getUserByUsername(String username) {
        return getConnection().map(conn -> {
            try {
                ResultSet results = conn.createStatement().executeQuery(String.format(get_user_by_username, username));
                if (results.next()) {
                    return Optional.of(new User(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                return Optional.<User>empty();
            }
            return Optional.<User>empty();
        }).orElse(Optional.<User>empty());
    }

    @Override
    public Optional<User> getUserById(UUID userId) {
        return getConnection().map(conn -> {
            try {
                ResultSet results = conn.createStatement().executeQuery(String.format(get_user_by_id, userId));
                if (results.next()) {
                    return Optional.of(new User(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                return Optional.<User>empty();
            }
            return Optional.<User>empty();
        }).orElse(Optional.<User>empty());
    }


    public Optional<OffsetDateTime> getUserCreatedAt(UUID userId) {
        Optional<Connection> opConn = getConnection();
        if (opConn.isPresent()) {
            try {
                PreparedStatement pstmt = conn.prepareStatement(get_user_creation_time);
                pstmt.setObject(1, userId);
                ResultSet resultSet = pstmt.executeQuery();
                if (resultSet.next()) {
                    OffsetDateTime creation = resultSet.getObject("created_at", OffsetDateTime.class);
                    return Optional.of(creation);
                }
                throw new SQLException("user not found");
            } catch (SQLException throwables) {
                logger.error("error getting user creation date: {}", throwables.getMessage());
            }
            return Optional.empty();
        } else {
            return Optional.empty();
        }
    }

    @Override
    public List<User> getUsersByPhoneNumbers(List<String> phoneNumbers) {
        List<User> users = new ArrayList<>();
        if (getConnection().isPresent() && phoneNumbers != null && !phoneNumbers.isEmpty()) {
            try {
                String inClause = phoneNumbers.stream().map(p -> "'" + p + "'").collect(Collectors.joining(","));
                String query = "SELECT * FROM users WHERE phone_number IN (" + inClause + ");";
                ResultSet results = getConnection().get().createStatement().executeQuery(query);
                while (results.next()) {
                    users.add(new User(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return users;
    }

    @Override
    public void putUser(User user) throws Exception {
        if (getConnection().isPresent()) {
            PreparedStatement ps = getConnection().get().prepareStatement(put_user);
            int i = 1;
            ps.setObject(i++, user.accountVerified);
            ps.setString(i++, user.getActualUsername());
            ps.setString(i++, user.getFirstName());
            ps.setString(i++, user.getLastName());
            ps.setString(i++, user.getEmail());
            ps.setString(i++, user.getPhoneNumber());
            ps.setBytes(i++, user.getPasswordHash());
            ps.setBytes(i++, user.getPasswordSalt());
            ps.executeUpdate();
        } else {
            throw new Exception("No database connection");
        }
    }

    @Override
    public Session getSession(UUID sessionId) {
        return sessionTable.get(sessionId);
    }

    @Override
    public boolean isValidSession(UUID sessionId) {
        return sessionTable.containsKey(sessionId);
    }

    @Override
    public void removeSession(UUID sessionId) {
        sessionTable.remove(sessionId);
    }

    @Override
    public void putSession(UUID userId, UUID sessionId) throws Exception {
        Session sess = new Session(userId, sessionId);
        sessionTable.put(sess.sessionId, sess);
    }

    @Override
    public void verifyUserByTokenString(String token) {
        try (PreparedStatement ps = getConnection().get().prepareStatement(verify_user_by_token)) {
            ps.setObject(1, Base64.getUrlDecoder().decode(token));
            ps.executeUpdate();
        } catch (SQLException e) {
            logger.error("Error verifying user by token", e.getMessage());
        }
    }

}
