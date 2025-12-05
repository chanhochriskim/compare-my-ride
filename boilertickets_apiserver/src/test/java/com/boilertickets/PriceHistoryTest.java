package com.boilertickets;

import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.events.EventDB;
import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.model.Event;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.time.OffsetDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class PriceHistoryTest {
    Logger logger = Logger.getLogger(PriceHistoryTest.class.getName());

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

        // 2) Insert two events with the same name but different prices and timestamps
        EventDB db = EventDBPostgres.getInstance().get();
        String eventName = "Price History Test Event" + UUID.randomUUID().toString();

        EventDTO event1 = new EventDTO()
                .name(eventName)
                .description("Event 1 description")
                .dateTime(OffsetDateTime.now().plusDays(1))
                .location(new Location().latitude(0.0).longitude(0.0))
                .hostId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                .organizerId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                ._private(false)
                .internalTicketCount(20)
                .internalOfferings(List.of())
                .externalOfferings(List.of())
                .minimumPrice(10.0);

        EventDTO event2 = new EventDTO()
                .name(eventName)
                .description("Event 2 description")
                .dateTime(OffsetDateTime.now().plusDays(2))
                .location(new Location().latitude(0.0).longitude(0.0))
                .hostId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                .organizerId(UUID.fromString("11111111-1111-1111-1111-111111111111"))
                ._private(false)
                .internalTicketCount(20)
                .internalOfferings(List.of())
                .externalOfferings(List.of())
                .minimumPrice(20.0);
        
        // Insert events with a slight delay to ensure different creation timestamps
        db.insertEvent(new Event(event1));
        Thread.sleep(10); // Small delay
        db.insertEvent(new Event(event2));

        // 3) Perform a GET request to the price-history endpoint
        String content = this.mockMvc.perform(
                    get("/events/price-history/" + eventName)
                            .header("X-Session-Token", "Bearer " + loginToken)
                )
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();

        logger.log(Level.INFO, "Price History Response: {0}", content);

        // 4) Deserialize and assert the response
        List<Double> priceHistory = objectMapper.readValue(content, new TypeReference<List<Double>>() {});
        List<Double> expectedPrices = Arrays.asList(10.0, 20.0);

        assertEquals(expectedPrices, priceHistory, "The price history should match the inserted event prices in chronological order.");
    }
}
