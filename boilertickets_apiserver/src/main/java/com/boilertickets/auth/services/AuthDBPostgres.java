package com.boilertickets.auth.services;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;
import java.util.stream.StreamSupport;

import org.springframework.stereotype.Repository;

import com.boilertickets.model.Session;
import com.boilertickets.model.UserAuthDetail;

@Repository
public class AuthDBPostgres implements AuthDBConn {

    private static String url = "jdbc:postgresql://localhost:5432";
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");
    private static String database = System.getenv("PGDATABASE");

    static private Connection conn = null;

    private static final String delete_user_by_id = "DELETE FROM users WHERE user_id = %s;";
    private static final String get_user_by_id = "Select * FROM users WHERE user_id = %s;";
    private static final String get_user_by_email = "Select * FROM users WHERE email = '%s';";
    private static final String get_user_by_username = "Select * FROM users WHERE username = %s;";
    private static final String get_all_users = "SELECT * FROM users;";
    private static final String get_num_users = "SELECT COUNT(*) FROM users;";
    private static final String put_user = "INSERT INTO users (username, firstName, lastName, email, password_hash, password_salt) VALUES (?, ?, ?, ?, ?, ?);";

    ConcurrentHashMap<UUID, Session> sessionTable;

    public AuthDBPostgres() {
        sessionTable = new ConcurrentHashMap<>();
    }

    static private Optional<Connection> getConnection() {
        if (conn == null) {
            try {
                String dburl = url + "/" + database;
                conn = DriverManager.getConnection(dburl, user, password);
            } catch (SQLException e) {
                e.printStackTrace();
                return Optional.empty();
            }
        }
        return Optional.of(conn);
    }

    @Override
    public <S extends UserAuthDetail> S save(S entity) {
        try {
            putUser(entity);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return entity;
    }

    @Override
    public <S extends UserAuthDetail> Iterable<S> saveAll(Iterable<S> entities) {
        entities.spliterator().forEachRemaining(entity -> {
            try {
                putUser(entity);
            } catch (Exception e) {
                throw new NullPointerException();

            }
        });
        return entities;
    }

    @Override
    public Optional<UserAuthDetail> findById(UUID id) {
        return getUserById(id);

    }

    @Override
    public boolean existsById(UUID id) {
        Optional<UserAuthDetail> u = getUserById(id);
        return !(u.isEmpty() || u.get() == null);
    }

    @Override
    public Iterable<UserAuthDetail> findAll() {
        ArrayList<UserAuthDetail> list = null;
        if (getConnection().isPresent()) {
            try {

                ResultSet results = getConnection().get().createStatement().executeQuery(get_all_users);
                list = new ArrayList<>();
                while (results.next()) {
                    list.add(new UserAuthDetail(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                list = new ArrayList<>();
            }
        }
        return list;
    }

    @Override
    public Iterable<UserAuthDetail> findAllById(Iterable<UUID> ids) {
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
        getConnection().ifPresent(conn -> {
            try {
                conn
                        .createStatement()
                        .executeUpdate(String.format(delete_user_by_id, id.toString()));
            } catch (SQLException e) {
                e.printStackTrace();
            }
        });
    }

    @Override
    public void delete(UserAuthDetail entity) {
        deleteById(entity.getUserId());
    }

    @Override
    public void deleteAllById(Iterable<? extends UUID> ids) {
        StreamSupport.stream(ids.spliterator(), false)
                .forEach(id -> deleteById(id));
    }

    @Override
    public void deleteAll(Iterable<? extends UserAuthDetail> entities) {
        StreamSupport.stream(entities.spliterator(), false)
                .forEach(user -> deleteById(user.getUserId()));
    }

    @Override
    public void deleteAll() {
        throw new UnsupportedOperationException("Unimplemented method 'deleteAll'");
    }

    @Override
    public Optional<UserAuthDetail> getUserByEmail(String email) {
        return getConnection().map(conn -> {
            try {
                ResultSet results = conn.createStatement().executeQuery(String.format(get_user_by_email, email));
                if (results.next()) {
                    return Optional.of(new UserAuthDetail(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                return Optional.<UserAuthDetail>empty();
            }
            return Optional.<UserAuthDetail>empty();
        }).orElse(Optional.<UserAuthDetail>empty());
    }

    @Override
    public Optional<UserAuthDetail> getUserByUsername(String username) {
        return getConnection().map(conn -> {
            try {
                ResultSet results = conn.createStatement().executeQuery(String.format(get_user_by_username, username));
                if (results.next()) {
                    return Optional.of(new UserAuthDetail(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                return Optional.<UserAuthDetail>empty();
            }
            return Optional.<UserAuthDetail>empty();
        }).orElse(Optional.<UserAuthDetail>empty());
    }

    @Override
    public Optional<UserAuthDetail> getUserById(UUID userId) {
        return getConnection().map(conn -> {
            try {
                ResultSet results = conn.createStatement().executeQuery(String.format(get_user_by_id, userId));
                if (results.next()) {
                    return Optional.of(new UserAuthDetail(results));
                }
            } catch (Exception e) {
                e.printStackTrace();
                return Optional.<UserAuthDetail>empty();
            }
            return Optional.<UserAuthDetail>empty();
        }).orElse(Optional.<UserAuthDetail>empty());
    }

    @Override
    public void putUser(UserAuthDetail user) throws Exception {
        if (getConnection().isPresent()) {
            PreparedStatement ps = getConnection().get().prepareStatement(put_user);
            ps.setString(1, user.getActualUsername());
            ps.setString(2, user.getFirstName());
            ps.setString(3, user.getLastName());
            ps.setString(4, user.getEmail());
            ps.setBytes(5, user.getPasswordHash());
            ps.setBytes(6, user.getPasswordSalt());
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

}
