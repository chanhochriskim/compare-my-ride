package com.boilertickets.badges;

import com.boilertickets.badges.api.BadgesApi;
import com.boilertickets.badges.api.model.Badge;
import com.boilertickets.badges.api.model.BadgeCreate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@RestController
public class BadgesController implements BadgesApi {

    private final BadgesService badgesService;

    @Autowired
    public BadgesController(BadgesService badgesService) {
        this.badgesService = badgesService;
    }

    @Override
    public ResponseEntity<Badge> badgesPost(@Valid @RequestBody BadgeCreate badgeCreate) {
        com.boilertickets.badges.Badge badge = new com.boilertickets.badges.Badge();
        badge.setUserId(badgeCreate.getUserId());
        badge.setBadgeName(badgeCreate.getBadgeName());

        badgesService.addBadge(badge);

        Badge responseBadge = new Badge();
        responseBadge.setUserId(badge.getUserId());
        responseBadge.setBadgeName(badge.getBadgeName());

        return new ResponseEntity<>(responseBadge, HttpStatus.CREATED);
    }

    @Override
    public ResponseEntity<List<Badge>> badgesGet(@Valid @RequestParam("userId") UUID userId) {
        List<com.boilertickets.badges.Badge> badges = badgesService.getBadgesByUserId(userId);
        List<Badge> responseBadges = badges.stream()
                .map(dbBadge -> {
                    Badge apiBadge = new Badge();
                    apiBadge.setUserId(dbBadge.getUserId());
                    apiBadge.setBadgeName(dbBadge.getBadgeName());
                    apiBadge.setCreatedAt(dbBadge.getCreatedAt());
                    return apiBadge;
                })
                .collect(Collectors.toList());
        return ResponseEntity.ok(responseBadges);
    }
}
