package com.boilertickets;

import java.sql.Connection;
import java.sql.ResultSet;
import java.time.OffsetDateTime;
import java.time.temporal.TemporalAmount;
import java.util.Base64;
import java.util.Map;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;

import static org.hamcrest.Matchers.greaterThan;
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
import com.boilertickets.events.EventDB;
import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.events.api.model.EventSearchDTO;
import com.boilertickets.events.api.model.EventSearchSaveDTO;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.events.api.model.SearchesGet200Response;
import com.boilertickets.model.Event;
import com.fasterxml.jackson.databind.ObjectMapper;

// @ActiveProfiles(value = "test")
// @AutoConfigureMockMvc(addFilters = false)
@SpringBootTest
@AutoConfigureMockMvc
class FilterEventsByPriceTest {
        Logger logger = Logger.getLogger(FilterEventsByPriceTest.class.getName());
        String testUserEmail = "registertest@boilertickets.com";
        String testUserPassword = "securepassword";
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
                                .perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON)
                                                .content(jsonAuthRequest));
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
                map.add("radiusMeters", "30000");
                map.add("startDate", "");
                map.add("endDate", "");

                MockHttpServletResponse result = mockMvc
                                .perform(get("/events/").params(map).header("X-Session-Token", "Bearer " + loginToken))
                                .andReturn().getResponse();
                logger.info(result.getContentAsString());
        }
}