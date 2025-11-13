package com.boilertickets.auth.services;

import java.util.UUID;
import java.util.List;
import java.util.Optional;

import org.springframework.data.repository.CrudRepository;
import org.springframework.stereotype.Repository;

import com.boilertickets.model.Session;
import com.boilertickets.model.User;

@Repository
public interface AuthDBConn extends CrudRepository<User, UUID> {

    public Optional<User> getUserByEmail(String email);

    public Optional<User> getUserByUsername(String username);

    public Optional<User> getUserById(UUID userId);

    public List<User> getUsersByPhoneNumbers(List<String> phoneNumbers);

    public void putUser(User user) throws Exception;

    public void putSession(UUID userId, UUID sessionId) throws Exception;

    public Session getSession(UUID sessionId);

    /**
     * Checks if the session token exists and is valid.
     */
    public boolean isValidSession(UUID sessionId);

    /**
     * Removes the session token from the database (logout).
     */
    public void removeSession(UUID sessionId);

    public void verifyUserByTokenString(String token);
}
