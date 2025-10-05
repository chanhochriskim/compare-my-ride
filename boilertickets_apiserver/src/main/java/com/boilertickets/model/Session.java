package com.boilertickets.model;

import java.util.UUID;

public class Session {

    public UUID sessionId;
    public UUID userId;

    public Session(UUID userId) {
        this.userId = userId;
        this.sessionId = UUID.randomUUID();
    }

        public Session(UUID userId, UUID sessID) {
        this.userId = userId;
        this.sessionId = sessID;
    }
}
