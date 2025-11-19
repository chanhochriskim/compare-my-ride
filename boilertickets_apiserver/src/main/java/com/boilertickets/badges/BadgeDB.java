package com.boilertickets.badges;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.stereotype.Repository;

@Repository
public abstract class BadgeDB {

    public static Optional<BadgeDB> getInstance() {
        return Optional.empty();
    }

    public abstract void addBadge(Badge badge);

    public abstract List<Badge> getBadgesByUserId(UUID userId);
}
