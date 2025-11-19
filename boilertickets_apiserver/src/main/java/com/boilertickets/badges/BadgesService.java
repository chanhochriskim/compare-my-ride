package com.boilertickets.badges;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
public class BadgesService {

    private final BadgeDB badgeDB;

    @Autowired
    public BadgesService(BadgeDB badgeDB) {
        this.badgeDB = badgeDB;
    }

    public void addBadge(Badge badge) {
        badgeDB.addBadge(badge);
    }

    public List<Badge> getBadgesByUserId(UUID userId) {
        return badgeDB.getBadgesByUserId(userId);
    }
}
