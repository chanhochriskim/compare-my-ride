package com.boilertickets.badges;

import com.boilertickets.Util;
import com.boilertickets.badges.api.BadgesApi;
import com.boilertickets.badges.api.model.BadgeCreate;
import com.boilertickets.badges.api.model.Badge; // Correct Badge import

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import com.boilertickets.model.User; // Correct User import

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;


@RestController
@RequestMapping("/badges")
public class BadgeApi implements BadgesApi {
    private final BadgeDB badgeDB;

    @Autowired
    public BadgeApi(BadgeDB badgeDB) {
        this.badgeDB = badgeDB;
    }

    @Override
    public ResponseEntity<List<Badge>> badgesGet(
        @NotNull @Valid @RequestParam(value = "userId", required = true) UUID userId
    ) {
        List<com.boilertickets.badges.Badge> badgesFromDb = badgeDB.getBadgesByUserId(userId);
        
        // Convert the database Badge objects to the API model Badge objects
        List<Badge> apiBadges = badgesFromDb.stream()
            .map(dbBadge -> {
                Badge apiBadge = new Badge(); // Use no-arg constructor
                apiBadge.setUserId(dbBadge.getUserId());
                apiBadge.setBadgeName(dbBadge.getBadgeName());
                apiBadge.setCreatedAt(dbBadge.getCreatedAt());
                return apiBadge;
            })
            .toList();

        return ResponseEntity.ok(apiBadges);
    }

    @Override
    public ResponseEntity<Badge> badgesPost(
        @Valid @RequestBody BadgeCreate badgeCreate
    ) {
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }

        // Create a new Badge object from BadgeCreate for database insertion
        com.boilertickets.badges.Badge dbBadge = new com.boilertickets.badges.Badge(badgeCreate.getUserId(), badgeCreate.getBadgeName(), OffsetDateTime.now());

        // Add the badge to the database
        badgeDB.addBadge(dbBadge);

        // Convert the database Badge object to the API model Badge object for response
        Badge apiBadge = new Badge(); // Use no-arg constructor
        apiBadge.setUserId(dbBadge.getUserId());
        apiBadge.setBadgeName(dbBadge.getBadgeName());
        apiBadge.setCreatedAt(dbBadge.getCreatedAt());

        return ResponseEntity.status(HttpStatus.CREATED).body(apiBadge);
    }
}