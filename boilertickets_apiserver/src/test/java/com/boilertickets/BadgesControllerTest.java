package com.boilertickets;

import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.badges.api.model.Badge;
import com.boilertickets.badges.api.model.BadgeCreate;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
public class BadgesControllerTest {
/*
    private static final Logger logger = LoggerFactory.getLogger(BadgesControllerTest.class);

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    private String sessionToken;
    private UUID userId;

    @BeforeEach
    void setUp() throws Exception {
        // Log in as an existing user to get a valid session token
        AuthRequest authRequest = new AuthRequest("chrisEvans@gmail.com", "Googlele");
        MvcResult loginResult = mockMvc.perform(post("/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(authRequest)))
                .andExpect(status().isOk())
                .andReturn();

        String loginResponse = loginResult.getResponse().getContentAsString();
        sessionToken = "Bearer " + objectMapper.readTree(loginResponse).get("message").asText();

        // This UUID is used in other tests and corresponds to a user in the test database.
        userId = UUID.fromString("11111111-1111-1111-1111-111111111111");
    }

    @Test
    void testAddAndGetBadges() throws Exception {
        // 1. Add a new badge to a user
        String badgeName = "test-badge-" + UUID.randomUUID();
        BadgeCreate badgeCreate = new BadgeCreate();
        badgeCreate.setUserId(userId);
        badgeCreate.setBadgeName(badgeName);

        MvcResult addBadgeResult = mockMvc.perform(post("/badges")
                        .header("X-Session-Token", sessionToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(badgeCreate)))
                .andExpect(status().isCreated())
                .andReturn();

        String addBadgeResponse = addBadgeResult.getResponse().getContentAsString();
        Badge createdBadge = objectMapper.readValue(addBadgeResponse, Badge.class);

        assertNotNull(createdBadge);
        assertEquals(userId, createdBadge.getUserId());
        assertEquals(badgeName, createdBadge.getBadgeName());
        logger.info("Successfully added badge '{}' to user {}", badgeName, userId);

        // 2. Get badges for that user to verify the addition
        MvcResult getBadgesResult = mockMvc.perform(get("/badges")
                        .header("X-Session-Token", sessionToken)
                        .param("userId", userId.toString()))
                .andExpect(status().isOk())
                .andReturn();

        String getBadgesResponse = getBadgesResult.getResponse().getContentAsString();
        List<Badge> userBadges = objectMapper.readValue(getBadgesResponse, new TypeReference<List<Badge>>() {});

        assertNotNull(userBadges);
        assertTrue(userBadges.size() > 0, "Expected to find at least one badge for the user.");

        boolean foundBadge = userBadges.stream()
                .anyMatch(b -> b.getBadgeName().equals(badgeName) && b.getUserId().equals(userId));

        assertTrue(foundBadge, "The newly created badge was not found in the user's badge list.");
        logger.info("Successfully retrieved and verified badge '{}' for user {}", badgeName, userId);
    }
        */
}
