package com.boilertickets.history;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.stereotype.Repository;

@Repository
public abstract class HistoryDB {

    public static Optional<HistoryDB> getInstance() {
        return Optional.empty();
    }

    public abstract List<String> getFriendsAttendedEvents(UUID userId);
}
