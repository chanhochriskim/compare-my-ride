package com.boilertickets.social;

import com.boilertickets.Util;
import com.boilertickets.auth.services.AuthDBPostgres;
import com.boilertickets.model.User;
import com.boilertickets.social.api.UserIdApi;
import com.boilertickets.social.services.SocialService;

import jakarta.validation.Valid;

import com.boilertickets.social.api.MeApi;
import com.boilertickets.social.api.model.FriendModify;
import com.boilertickets.social.api.model.FriendRequest;
import com.boilertickets.social.api.model.MeChangeAccountPostRequest;
import com.boilertickets.social.api.model.MePatchRequest;
import com.boilertickets.social.api.model.SearchFilters;
import com.boilertickets.social.api.model.UserProfile;

import org.slf4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

// act as endpoint.java --> handles HTTP request (maps to route)
// endpoint / route handler (@app.post in fastAPI for example)
// basically receive the HTTP request, call socialservice to do the actual work, then return the response
// note: @RestController = makes this class respond to HTTP request.
// @RequestMapping = base path (all starts with /users/me)

@RestController
@RequestMapping("/users")
public class SocialController implements MeApi, UserIdApi {
    Logger l = org.slf4j.LoggerFactory.getLogger(SocialController.class);
    private final SocialService socialService;

    @Autowired
    public SocialController(SocialService socialService) {
        this.socialService = socialService;
    }

    // POST /users/me/change-account (matches with social.yaml)
    @Override
    public ResponseEntity<String> meChangeAccountPost(
            @Valid MeChangeAccountPostRequest MeChangeAccountPostRequest) {
        l.error("In changeAccountInfo");
        try {
            String email = MeChangeAccountPostRequest.getEmail();
            String firstName = MeChangeAccountPostRequest.getFirstName();
            String lastName = MeChangeAccountPostRequest.getLastName();

            // we already know current user's ID
            Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
            User currentUser = (User) authentication.getPrincipal();
            l.info(String.format("Changing userid %s email: %s firstName %s lastName %s", currentUser.getUserId(),
                    email, firstName, lastName));

            // call service layer to perform DB update
            boolean updated = socialService.updateUserAccountInfo(currentUser.getUserId(), email, firstName,
                    lastName);

            if (updated) {
                return ResponseEntity.ok("Account information updated successfully.");
            } else {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body("Failed to update account info. Please check your input.");
            }

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("An error occurred while updating account info.");
        }
    }

    @Override
    public ResponseEntity<Void> meFriendsDelete(@Valid FriendModify friendModify) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeFriendsDelete'");
    }

    @Override
    public ResponseEntity<List<UserProfile>> meFriendsGet() {
        l.info("In GET /users/me/friends");
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        User currentUser = (User) authentication.getPrincipal();
        l.info(String.format("Getting friends for userid %s", currentUser.getUserId()));
        List<User> friends = socialService.getFriendsList(currentUser.getUserId());
        List<UserProfile> friendProfiles = friends.stream().map(friend -> {
            UserProfile profile = new UserProfile();
            profile.setId(friend.getUserId());
            profile.setEmail(friend.getEmail());
            profile.setUsername(friend.getUsername());
            profile.setFirstName(friend.getFirstName());
            profile.setLastName(friend.getLastName());
            return profile;
        }).toList();
        return ResponseEntity.ok(friendProfiles);
    }

    @Override
    public ResponseEntity<Void> meFriendsPost(@Valid FriendRequest friendRequest) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeFriendsPost'");
    }

    @Override
    public ResponseEntity<UserProfile> meGet() {
        return Util.getCurrentUser().flatMap( caller -> socialService.getUser(caller.getUserId()))
                            .map( fetchedProfile -> {
                                l.warn("userIdGet: {}", fetchedProfile);
                                return fetchedProfile.toUserProfile();
                            })
                            .map(ResponseEntity::ok)
                            .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND).build());
    }

    @Override
    public ResponseEntity<UserProfile> mePatch(@Valid MePatchRequest mePatchRequest) {
        try {
            Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
            User currentUser = (User) authentication.getPrincipal();
            String phoneNumber = mePatchRequest.getPhoneNumber();

            if (phoneNumber != null && !phoneNumber.isEmpty()) {
                l.info(String.format("Updating phone number for userid %s to %s", currentUser.getUserId(), phoneNumber));
                boolean updated = socialService.updateUserPhoneNumber(currentUser.getUserId(), phoneNumber);
                if (updated) {
                    // Optionally, you can return the updated user profile
                    UserProfile userProfile = new UserProfile();
                    userProfile.setId(currentUser.getUserId());
                    userProfile.setEmail(currentUser.getEmail());
                    userProfile.setUsername(currentUser.getActualUsername());
                    userProfile.setFirstName(currentUser.getFirstName());
                    userProfile.setLastName(currentUser.getLastName());
                    // The phone number is not part of the UserProfile in the schema, so we can't set it here.
                    return ResponseEntity.ok(userProfile);
                } else {
                    return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(null);
                }
            }

            // Handle other patchable fields here if any

            return ResponseEntity.ok(null);

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(null);
        }
    }

    @Override
    public ResponseEntity<List<SearchFilters>> meSearchesGet() {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeSearchesGet'");
    }

    @Override
    public ResponseEntity<Void> meSearchesPost(@Valid SearchFilters searchFilters) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeSearchesPost'");
    }

    @Override
    public ResponseEntity<UserProfile> userIdGet(UUID userId) {
        return socialService.getUser(userId)
                            .map( u -> {
                                l.warn("userIdGet: {} - {}", u.getUsername(), u.getUserId());
                                return u.toUserProfile();
                            })
                            .map(ResponseEntity::ok)
                            .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND).build());
    }
}
