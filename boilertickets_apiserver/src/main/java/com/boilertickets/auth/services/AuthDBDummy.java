package com.boilertickets.auth.services;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;
import java.util.stream.StreamSupport;

import org.springframework.stereotype.Repository;

import com.boilertickets.model.Session;
import com.boilertickets.model.User;

public class AuthDBDummy implements AuthDBConn {

    ConcurrentHashMap<String, User> authTableByUsernameDummy;
    ConcurrentHashMap<String, User> authTableByEmailDummy;
    ConcurrentHashMap<UUID, User> authTableByUserIdDummy;
    ConcurrentHashMap<UUID, Session> sessionTableDummy;

    public AuthDBDummy() {
        sessionTableDummy = new ConcurrentHashMap<>();
        authTableByUsernameDummy = new ConcurrentHashMap<>();
        authTableByEmailDummy = new ConcurrentHashMap<>();
        authTableByUserIdDummy = new ConcurrentHashMap<>();
    }

    @Override
    public Optional<User> getUserByUsername(String username) {
        return Optional.ofNullable(authTableByEmailDummy.get(username));
    }

    @Override
    public Optional<User> getUserByEmail(String email) {
        return Optional.ofNullable(authTableByEmailDummy.get(email));
    }

    @Override
    public Optional<User> getUserById(UUID userId) {
        return Optional.ofNullable(authTableByUserIdDummy.get(userId));
    }

    @Override
    public void putUser(User user) throws Exception {
        if (user.getUsername() == null || user.getFirstName() == null || user.getLastName() == null) {
            throw new Exception("Nonfillable null fields");
        }
        if (user.getUserId() != null) {
            throw new Exception("User Id should not be filled");
        }
        user.setUserId(UUID.randomUUID());
        authTableByUsernameDummy.put(user.getUsername(), user);
        authTableByEmailDummy.put(user.getEmail(), user);
        authTableByUserIdDummy.put(user.getUserId(), user);
    }

    public void deleteUser(User user) {
        if (authTableByEmailDummy.contains(user.getEmail())
                && authTableByUsernameDummy.contains(user.getUsername())
                && authTableByUserIdDummy.contains(user.getUserId())) {
            authTableByUsernameDummy.remove(user.getUsername());
            authTableByEmailDummy.remove(user.getEmail());
            authTableByUserIdDummy.remove(user.getUserId());
        }
    }

    @Override
    public Session getSession(UUID sessionId) {
        return sessionTableDummy.get(sessionId);
    }

    @Override
    public boolean isValidSession(UUID sessionId) {
        return sessionTableDummy.containsKey(sessionId);
    }

    @Override
    public void removeSession(UUID sessionId) {
        sessionTableDummy.remove(sessionId);
    }

    @Override
    public void putSession(UUID userId, UUID sessionId) throws Exception {
        Session sess = new Session(userId, sessionId);
        sessionTableDummy.put(sess.sessionId, sess);
    }

    @Override
    public <S extends User> S save(S entity) {
        try {
            putUser(entity);
        } catch (Exception e) {
            return null;
        }
        return entity;
    }

    @Override
    public <S extends User> Iterable<S> saveAll(Iterable<S> entities) {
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
        return authTableByEmailDummy.values();
    }

    @Override
    public Iterable<User> findAllById(Iterable<UUID> ids) {
        return StreamSupport.stream(ids.spliterator(), false)
                .filter(authTableByUserIdDummy::containsKey)
                .map(authTableByUserIdDummy::get)
                .collect(Collectors.toList());
    }

    @Override
    public long count() {
        return authTableByUserIdDummy.size();
    }

    @Override
    public void deleteById(UUID id) {
        getUserById(id).ifPresent(user -> deleteUser(user));
    }

    @Override
    public void delete(User entity) {
        deleteUser(entity);
    }

    @Override
    public void deleteAllById(Iterable<? extends UUID> ids) {
        StreamSupport.stream(ids.spliterator(), false)
                .filter(authTableByUserIdDummy::containsKey)
                .forEach(id -> deleteById(id));
    }

    @Override
    public void deleteAll(Iterable<? extends User> entities) {
        StreamSupport.stream(entities.spliterator(), false)
                .forEach(user -> delete(user));

    }

    @Override
    public void deleteAll() {
        authTableByEmailDummy.clear();
        authTableByUserIdDummy.clear();
        authTableByUsernameDummy.clear();
    }

    @Override
    public void verifyUserByTokenString(String token) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'verifyUserByTokenString'");
    }

    @Override
    public List<User> getUsersByPhoneNumbers(List<String> phoneNumbers) {
        return new ArrayList<>();
    }
}
