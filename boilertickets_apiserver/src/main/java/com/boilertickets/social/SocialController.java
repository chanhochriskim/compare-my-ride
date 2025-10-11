package com.boilertickets.social;
import com.boilertickets.social.services.SocialService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;


// act as endpoint.java --> handles HTTP request (maps to route)
// endpoint / route handler (@app.post in fastAPI for example)
// basically receive the HTTP request, call socialservice to do the actual work, then return the response
// note: @RestController = makes this class respond to HTTP request.
// @RequestMapping = base path (all starts with /users/me)

@RestController
@RequestMapping("/users/me")
public class SocialController {

    private final SocialService socialService;

    @Autowired
    public SocialController(SocialService socialService) {
        this.socialService = socialService;
    }

    // POST /users/me/change-account (matches with social.yaml)
    @PostMapping("/change-account")
    public ResponseEntity<String> changeAccountInfo(@RequestBody Map<String, Object> payload) {
        try {
            String email = (String) payload.get("email");
            String firstName = (String) payload.get("firstName");
            String lastName = (String) payload.get("lastName");

            // **** MOCKED **** (should be changed) --> will come from 'session/auth' later
            // for now, assume we already know current user's ID 
            String userId = "mock-user-id-123";  

            // call service layer to perform DB update
            boolean updated = socialService.updateUserAccountInfo(userId, email, firstName, lastName);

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
}

