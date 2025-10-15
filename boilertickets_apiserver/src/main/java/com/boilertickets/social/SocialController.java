package com.boilertickets.social;

import com.boilertickets.model.UserAuthDetail;
import com.boilertickets.social.services.SocialService;

import jakarta.validation.Valid;

import com.boilertickets.social.api.UsersApi;
import com.boilertickets.social.api.model.FriendModify;
import com.boilertickets.social.api.model.FriendRequest;
import com.boilertickets.social.api.model.SearchFilters;
import com.boilertickets.social.api.model.UserProfile;
import com.boilertickets.social.api.model.UsersMeChangeAccountPostRequest;
import com.boilertickets.social.api.model.UsersMePatchRequest;

import org.slf4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

// act as endpoint.java --> handles HTTP request (maps to route)
// endpoint / route handler (@app.post in fastAPI for example)
// basically receive the HTTP request, call socialservice to do the actual work, then return the response
// note: @RestController = makes this class respond to HTTP request.
// @RequestMapping = base path (all starts with /users/me)

@RestController
@RequestMapping("/users/me")
public class SocialController implements UsersApi {
    Logger l = org.slf4j.LoggerFactory.getLogger(SocialController.class);
    private final SocialService socialService;

    @Autowired
    public SocialController(SocialService socialService) {
        this.socialService = socialService;
    }

    // POST /users/me/change-account (matches with social.yaml)
    @PostMapping("/change-account")
    @Override
    public ResponseEntity<String> usersMeChangeAccountPost(
            @Valid UsersMeChangeAccountPostRequest usersMeChangeAccountPostRequest) {
        l.error("In changeAccountInfo");
        try {
            String email = usersMeChangeAccountPostRequest.getEmail();
            String firstName = usersMeChangeAccountPostRequest.getFirstName();
            String lastName = usersMeChangeAccountPostRequest.getLastName();

            // we already know current user's ID
            Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
            UserAuthDetail currentUser = (UserAuthDetail) authentication.getPrincipal();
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
    public ResponseEntity<Void> usersMeFriendsDelete(@Valid FriendModify friendModify) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeFriendsDelete'");
    }

    @Override
    public ResponseEntity<List<UserProfile>> usersMeFriendsGet() {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeFriendsGet'");
    }

    @Override
    public ResponseEntity<Void> usersMeFriendsPost(@Valid FriendRequest friendRequest) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeFriendsPost'");
    }

    @Override
    public ResponseEntity<UserProfile> usersMeGet() {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeGet'");
    }

    @Override
    public ResponseEntity<UserProfile> usersMePatch(@Valid UsersMePatchRequest usersMePatchRequest) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMePatch'");
    }

    @Override
    public ResponseEntity<List<SearchFilters>> usersMeSearchesGet() {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeSearchesGet'");
    }

    @Override
    public ResponseEntity<Void> usersMeSearchesPost(@Valid SearchFilters searchFilters) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'usersMeSearchesPost'");
    }

}
