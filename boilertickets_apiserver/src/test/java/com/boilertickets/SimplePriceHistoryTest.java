package com.boilertickets;

import com.boilertickets.auth.api.model.AuthRequest;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.logging.Level;
import java.util.logging.Logger;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class SimplePriceHistoryTest {
    Logger logger = Logger.getLogger(SimplePriceHistoryTest.class.getName());

    @Autowired
    private MockMvc mockMvc;

    @Test
    void testPriceHistoryApi() throws Exception {
        ObjectMapper objectMapper = new ObjectMapper()
                .registerModule(new com.fasterxml.jackson.datatype.jsr310.JavaTimeModule());

        // 1) Simulate login to get a session token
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

        // 2) Define a known event name from the test data
        String eventName = "cheap event";

        // 3) Perform a GET request to the price-history endpoint
        this.mockMvc.perform(
                    get("/events/price-history/" + eventName)
                            .header("X-Session-Token", "Bearer " + loginToken)
                )
                .andExpect(status().isOk()) // Expect HTTP 200 OK
                .andExpect(result -> {
                    String content = result.getResponse().getContentAsString();
                    logger.log(Level.INFO, "Price History Response: {0}", content);
                    // Optionally, assert that the response body is a non-empty JSON array
                    assert content.startsWith("[") && content.endsWith("]") && content.length() > 2;
                });
    }
}

