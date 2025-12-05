package com.boilertickets;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.OffsetDateTime;
import java.time.temporal.TemporalAmount;
import java.util.Arrays;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;

import static org.hamcrest.Matchers.greaterThan;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Order;
import org.junit.jupiter.api.Test;
import org.mockito.Mock;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;
import com.boilertickets.auth.services.AuthDBPostgres;
import com.boilertickets.auth.services.AuthService;
import com.boilertickets.contacts.api.model.UserContactsRequest;
import com.boilertickets.events.EventDB;
import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.events.api.model.EventSearchDTO;
import com.boilertickets.events.api.model.EventSearchSaveDTO;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.events.api.model.SearchesGet200Response;
import com.boilertickets.model.Event;
import com.boilertickets.model.Comment;
import com.fasterxml.jackson.databind.ObjectMapper;

// @ActiveProfiles(value = "test")
// @AutoConfigureMockMvc(addFilters = false)
@SpringBootTest
@AutoConfigureMockMvc
class BoilerticketsApiApplicationTests {
    Logger logger = Logger.getLogger(BoilerticketsApiApplicationTests.class.getName());
    String testUserEmail = "chrisEvans@gmail.com";
    String testUserPassword = "Googlele";
    String testUserUsername = "registertestuser";
    String testUserFirstName = "Register";
    String testUserLastName = "Test";
    String loginToken = "";
    boolean registered = false;
    boolean verified = false;
    boolean loggedIn = false;

    @Autowired
    private MockMvc mockMvc;

    String sessionToken = "";

    @Test
    void localTest() throws Exception {
        // Simple test to check DB connection works
        mockMvc.perform(post("/auth/login"));
        ObjectMapper objectMapper = new ObjectMapper()
                .registerModule(new com.fasterxml.jackson.datatype.jsr310.JavaTimeModule());
        AuthRequest authRequest = new AuthRequest("chrisEvans@gmail.com", "Googlele");
        String jsonAuthRequest = objectMapper.writeValueAsString(authRequest);
        ResultActions resultActs = this.mockMvc
                .perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON).content(jsonAuthRequest));
        String responseString = resultActs.andReturn().getResponse().getContentAsString();
        logger.log(Level.INFO, "Login response: {0}", responseString);
        // Extract token from response
        // Assuming response is like: {"message":"<token>"}
        loginToken = objectMapper.readTree(responseString).get("message").asText();
        EventDB db = EventDBPostgres.getInstance().get();
        EventDTO expensiveEvent = new EventDTO()
                .eventId(null)
                .name("expensive event")
                .description("expensive event description")
                .dateTime(OffsetDateTime.now().plusDays(1))
                .location(
                        new Location().latitude(0.0).longitude(0.0))
                .hostId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                .organizerId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                ._private(false)
                .internalTicketCount(20)
                .internalOfferings(null)
                .externalOfferings(null)
                .minimumPrice(3000.0);
        EventDTO cheapEvent = new EventDTO()
                .eventId(null)
                .name("cheap event")
                .description("cheap event description")
                .dateTime(OffsetDateTime.now().plusDays(1))
                .location(
                        new Location().latitude(0.0).longitude(0.0))
                .hostId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                .organizerId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                ._private(false)
                .internalTicketCount(20)
                .internalOfferings(null)
                .externalOfferings(null)
                .minimumPrice(3.0);
        db.insertEvent(new Event(cheapEvent));
        db.insertEvent(new Event(expensiveEvent));
        // Executing empty search
        MultiValueMap<String, String> map = new LinkedMultiValueMap<>();
        map.add("q", "");
        map.add("maxPrice", "30.0");
        map.add("lat", "0.0");
        map.add("lon", "0.0");
        map.add("radiusMeters","30000");
        map.add("startDate", "");
        map.add("endDate", "");

        MockHttpServletResponse result = mockMvc
                .perform(get("/events/").params(map).header("X-Session-Token", "Bearer " + loginToken)).andReturn().getResponse();
        logger.info(result.getContentAsString());
    }

        @Test
    void CommentsApiTest() throws Exception {
        ObjectMapper objectMapper = new ObjectMapper()
                .registerModule(new com.fasterxml.jackson.datatype.jsr310.JavaTimeModule());

        // 1) Login to get a session token (same pattern as your other tests)
        AuthRequest authRequest = new AuthRequest("chrisEvans@gmail.com", "Googlele");
        String jsonAuthRequest = objectMapper.writeValueAsString(authRequest);

        ResultActions loginResult = this.mockMvc
                .perform(post("/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(jsonAuthRequest))
                .andExpect(status().isOk());

        String loginResponse = loginResult.andReturn().getResponse().getContentAsString();
        String loginToken = objectMapper.readTree(loginResponse).get("message").asText();
        logger.info("Login token (truncated): " + (loginToken.length() > 10 ? loginToken.substring(0, 10) + "..." : loginToken));

        // 2) Use an event that exists in your dummy data
        String eventId = "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa";

        // 3) POST a new comment for that event as the current authenticated user
        String newCommentJson = "{ \"content\": \"Comment from CommentsApiTest\" }";

        MvcResult postResult = this.mockMvc.perform(
                    post("/events/" + eventId + "/comments")
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(newCommentJson)
                            .header("X-Session-Token", "Bearer " + loginToken)
                )
                .andExpect(status().isCreated())
                .andReturn();

        String postBody = postResult.getResponse().getContentAsString();
        logger.info("POST /events/{eventId}/comments response: " + postBody);

        // Extract the new commentId from the response
        UUID createdCommentId = UUID.fromString(
                objectMapper.readTree(postBody).get("commentId").asText()
        );

        // 4) GET comments for that event and ensure our comment shows up
        MvcResult getResult = this.mockMvc.perform(
                    get("/events/" + eventId + "/comments")
                            .header("X-Session-Token", "Bearer " + loginToken)
                )
                .andExpect(status().isOk())
                .andReturn();

        String getBody = getResult.getResponse().getContentAsString();
        logger.info("GET /events/{eventId}/comments response: " + getBody);

        List<Comment> comments = objectMapper.readValue(
                getBody,
                new com.fasterxml.jackson.core.type.TypeReference<List<Comment>>() {}
        );

        boolean found = comments.stream()
                .anyMatch(c -> createdCommentId.equals(c.getCommentId()));
        assertTrue(found, "Created comment should be present in GET response");

        // 5) DELETE (soft delete) that comment as the current user
        this.mockMvc.perform(
                    delete("/events/" + eventId + "/comments/" + createdCommentId)
                            .header("X-Session-Token", "Bearer " + loginToken)
                            .contentType(MediaType.APPLICATION_JSON)
                )
                .andExpect(status().isNoContent());

        // 6) GET again and confirm the comment is gone (soft-deleted)
        MvcResult getAfterDeleteResult = this.mockMvc.perform(
                    get("/events/" + eventId + "/comments")
                            .header("X-Session-Token", "Bearer " + loginToken)
                )
                .andExpect(status().isOk())
                .andReturn();

        String getAfterDeleteBody = getAfterDeleteResult.getResponse().getContentAsString();
        logger.info("GET after delete: " + getAfterDeleteBody);

        List<Comment> commentsAfterDelete = objectMapper.readValue(
                getAfterDeleteBody,
                new com.fasterxml.jackson.core.type.TypeReference<List<Comment>>() {}
        );

        boolean stillPresent = commentsAfterDelete.stream()
                .anyMatch(c -> createdCommentId.equals(c.getCommentId()));
        assertTrue(!stillPresent, "Deleted comment should NOT be present after soft delete");
    }


    @Test
    void ContactsTest() throws Exception {
        ObjectMapper objectMapper = new ObjectMapper()
                .registerModule(new com.fasterxml.jackson.datatype.jsr310.JavaTimeModule());

        // Login to get a session token
        AuthRequest authRequest = new AuthRequest("chrisEvans@gmail.com", "Googlele");
        String jsonAuthRequest = objectMapper.writeValueAsString(authRequest);
        ResultActions resultActs = this.mockMvc
                .perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON).content(jsonAuthRequest));
        String responseString = resultActs.andReturn().getResponse().getContentAsString();
        String loginToken = objectMapper.readTree(responseString).get("message").asText();

        // Assume users with these phone numbers exist in the test database
        List<String> phoneNumbers = Arrays.asList("0987654321", "1111111111");
        UserContactsRequest contactsRequest = new UserContactsRequest().phoneNumbers(phoneNumbers);
        String jsonContactsRequest = objectMapper.writeValueAsString(contactsRequest);

        MvcResult result = mockMvc.perform(post("/contacts/getUsersByPhoneNumbers")
                .contentType(MediaType.APPLICATION_JSON)
                .content(jsonContactsRequest)
                .header("X-Session-Token", "Bearer " + loginToken))
                .andExpect(status().isOk())
                .andReturn();

        String content = result.getResponse().getContentAsString();
        logger.info(content);
        List<Map<String, String>> users = objectMapper.readValue(content, new com.fasterxml.jackson.core.type.TypeReference<List<Map<String, String>>>() {});

        // Assuming 2 of the 3 phone numbers are found
        assertEquals(2, users.size());

        Map<String, String> userAInfo = users.stream().filter(u -> u.get("username").equals("benAdmin@gmail.com")).findFirst().get();
        assertEquals("Ben", userAInfo.get("firstName"));
        assertEquals("Admin", userAInfo.get("lastName"));

        Map<String, String> userBInfo = users.stream().filter(u -> u.get("username").equals("tmccabe@example.com")).findFirst().get();
        assertEquals("Thomas", userBInfo.get("firstName"));
        assertEquals("McCabe", userBInfo.get("lastName"));
    }
}