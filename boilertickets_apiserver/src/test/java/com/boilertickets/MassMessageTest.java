package com.boilertickets;

import static com.boilertickets.Util.*;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

import com.boilertickets.auth.services.AuthService;
import com.boilertickets.chats.api.model.MessageDTO;
import com.boilertickets.chats.api.model.SimpleChat;
import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.events.api.model.*;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.DeserializationFeature;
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

import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.boilertickets.Util;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@SpringBootTest
@AutoConfigureMockMvc
public class MassMessageTest {
    static Logger logger = LoggerFactory.getLogger(DeleteUserTest.class);
    static ObjectMapper objectMapper = new ObjectMapper()
        .registerModule(new com.fasterxml.jackson.datatype.jsr310.JavaTimeModule())
        .configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
    @Autowired
    private MockMvc mockMvc;


    final UserCreate hostUserCreate = new UserCreate("benkaplan@gmail.com", "Googlele", "Ben", "Kaplan", "bgkaplan");
    final AuthRequest hostUserLogin = new AuthRequest("benkaplan@gmail.com", "Googlele");
    final UserCreate[] attendeeUserCreates = new UserCreate[]{
        new UserCreate("attendeeOne@gmail.com", "Googlele", "attendee", "attendee", "attendeeOne"),
        new UserCreate("attendeeTwo@gmail.com", "Googlele", "attendee", "attendee", "attendeeTwo")
    };
    final AuthRequest[] attendeeAuthRequests = new AuthRequest[]{
        new AuthRequest("attendeeOne@gmail.com", "Googlele"),
        new AuthRequest("attendeeTwo@gmail.com", "Googlele")
    };
    final EventCreate ec = new EventCreate("MassMessageTestEvent", false, OffsetDateTime.now().plusDays(2))
        .location(new Location().latitude(0.0).longitude(0.0));


    @BeforeAll
    static void setup() {
        AuthService.test = true;
    }

    @AfterAll
    static void teardown() {
        AuthService.test = false;
    }

    @Test
    public void test() throws Exception {
        String hostLoginToken = RegisterUserAndLogin(mockMvc, objectMapper, hostUserCreate, hostUserLogin);
        String[] attendeeLoginToken = new String[attendeeAuthRequests.length];
        for (int i = 0; i < attendeeAuthRequests.length; i++) {
            attendeeLoginToken[i] = RegisterUserAndLogin(mockMvc, objectMapper, attendeeUserCreates[i], attendeeAuthRequests[i]);
        }

        EventDTO createdEvent = CreateEvent(mockMvc, objectMapper, hostLoginToken, ec);
        // Good through here. Attendance was not being marked =============
        for (String loginToken : attendeeLoginToken) {
            SetAttending(mockMvc, objectMapper, loginToken, new AttendingPostRequest()
                .eventId(createdEvent.getEventId())
                .attending(true));
        }

        EventDBPostgres.getInstance().flatMap(eventDB ->
                                                  eventDB.
                                                      getEventAttendees(createdEvent.getEventId()))
                       .ifPresent(attendees ->
                                      logger.warn("Event attendees: " + attendees));
        String sentMessage = "test mass message";
        MassMessage(mockMvc, objectMapper, hostLoginToken, createdEvent.getEventId(), sentMessage);
        for (String loginToken : attendeeLoginToken) {
            String receivedMessage = GetFirstMessageFromFirstChat(mockMvc, objectMapper, loginToken);
            assertEquals(sentMessage, receivedMessage);
        }

        for (String loginToken : attendeeLoginToken) {
            DeleteUser(mockMvc, objectMapper, loginToken);
        }
        DeleteUser(mockMvc, objectMapper, hostLoginToken);
    }
}