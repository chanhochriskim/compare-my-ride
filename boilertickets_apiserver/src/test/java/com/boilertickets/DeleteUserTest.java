package com.boilertickets;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;

import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;

import com.boilertickets.auth.AuthApi;
import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;
import com.boilertickets.auth.services.AuthService;
import com.fasterxml.jackson.databind.ObjectMapper;

@SpringBootTest
@AutoConfigureMockMvc
/**
 * Unit tests for sprint 2 story 3
 */
public class DeleteUserTest {
    Logger logger = LoggerFactory.getLogger(DeleteUserTest.class);
    ObjectMapper objectMapper = new ObjectMapper()
            .registerModule(new com.fasterxml.jackson.datatype.jsr310.JavaTimeModule());
    @Autowired
    private MockMvc mockMvc;

    final String email = "benkaplan@gmail.com";
    final String password = "Googlele";
    final UserCreate uc = new UserCreate(email, password, "Ben", "Kaplan", "bgkaplan");
    final AuthRequest ar = new AuthRequest(email, password);

    @BeforeAll
    static void setup() {
        AuthService.test = true;
    }

    @AfterAll
    static void teardown() {
        AuthService.test = false;
    }

    @Test
    void testDelete() throws Exception {
        int resultStatus = mockMvc.perform(post("/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(uc))).andReturn().getResponse().getStatus();
        logger.info("Registered user with status {}", resultStatus);
        MockHttpServletResponse loginResponse = mockMvc
                .perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(ar)))
                .andReturn().getResponse();
        String loginMessage = loginResponse.getContentAsString();
        int loginStatus = loginResponse.getStatus();
        String loginToken = objectMapper.readTree(loginMessage).get("message").asText();
        logger.info("Login response: {}", loginMessage);
        assertTrue(loginStatus >= 200 && loginStatus <= 300);
        assertTrue(!loginToken.equals(""));

        MockHttpServletResponse deleteResponse = mockMvc
                .perform(delete("/auth/me").header("x-session-token", "Bearer " + loginToken)).andReturn()
                .getResponse();
        int deleteStatus = deleteResponse.getStatus();
        assertTrue(deleteStatus >= 200 && deleteStatus <= 300);

        MockHttpServletResponse loginResponse2 = mockMvc
                .perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(ar)))
                .andReturn().getResponse();
        String loginMessage2 = loginResponse2.getContentAsString();
        int loginStatus2 = loginResponse2.getStatus();
        String loginToken2 = objectMapper.readTree(loginMessage2).get("message").asText();
        logger.info("Login response: {}", loginMessage2);
        assertTrue(loginStatus2 < 200 || loginStatus2 > 300);
        assertTrue(loginToken2.equals("Bad credentials"));

    }
}
