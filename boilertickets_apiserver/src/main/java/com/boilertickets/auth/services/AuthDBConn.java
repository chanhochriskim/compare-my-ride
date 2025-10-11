package com.boilertickets.auth.services;

import java.util.UUID;
import java.util.Optional;

import org.springframework.data.repository.CrudRepository;
import org.springframework.stereotype.Repository;

import com.boilertickets.model.Session;
import com.boilertickets.model.UserAuthDetail;

@Repository
public interface AuthDBConn extends CrudRepository<UserAuthDetail, UUID> {

    public Optional<UserAuthDetail> getUserByEmail(String email);

    public Optional<UserAuthDetail> getUserByUsername(String username);

    public Optional<UserAuthDetail> getUserById(UUID userId);

    public void putUser(UserAuthDetail user) throws Exception;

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

}
