package com.boilertickets;

import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;
import com.boilertickets.chats.api.model.MessageDTO;
import com.boilertickets.chats.api.model.SimpleChat;
import com.boilertickets.events.api.model.AttendingPostRequest;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.EventDTO;
import com.boilertickets.events.api.model.EventMassMessage;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;

public class TestUtil {

    /**
     * Register User and Login
     *
     * @param userCreate User Create request body
     * @param ar         Auth Request body
     * @return LoginToken
     * @throws Exception issue
     */
    public static String RegisterUserAndLogin(MockMvc mockMvc, ObjectMapper objectMapper, UserCreate userCreate, AuthRequest ar) throws Exception {
        mockMvc.perform(
                   post("/auth/register")
                       .contentType(MediaType.APPLICATION_JSON)
                       .content(
                           objectMapper.writeValueAsString(userCreate)
                               )
                       )
               .andReturn()
               .getResponse();
        MockHttpServletResponse loginResponse = mockMvc
            .perform(
                post("/auth/login")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        objectMapper.writeValueAsString(ar)
                            )
                    )
            .andReturn().getResponse();
        String loginMessage = loginResponse.getContentAsString();
        int loginStatus = loginResponse.getStatus();
        String loginToken = objectMapper
            .readTree(loginMessage)
            .get("message")
            .asText();
        assertTrue(loginStatus >= 200 && loginStatus <= 300);
        assertNotEquals("", loginToken);
        return loginToken;
    }

    public static void DeleteUser(MockMvc mockMvc, ObjectMapper objectMapper, String loginToken) throws Exception {
        MockHttpServletResponse deleteResponse = mockMvc
            .perform(delete("/auth/me").header("x-session-token", "Bearer " + loginToken))
            .andReturn()
            .getResponse();
        int deleteStatus = deleteResponse.getStatus();
        assertTrue(deleteStatus >= 200 && deleteStatus <= 300);

    }

    public static EventDTO CreateEvent(MockMvc mockMvc, ObjectMapper objectMapper, String loginToken, EventCreate ec) throws Exception {
        MockHttpServletResponse eventCreateResponse = mockMvc
            .perform(
                post("/events/")
                    .header("x-session-token", "Bearer " + loginToken)
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        objectMapper.writeValueAsBytes(ec)
                            )
                    )
            .andReturn()
            .getResponse();
        assertTrue(eventCreateResponse.getStatus() >= 200 && eventCreateResponse.getStatus() < 300);
        return objectMapper.readValue(eventCreateResponse.getContentAsByteArray(), EventDTO.class);
    }

    public static void SetAttending(MockMvc mockMvc, ObjectMapper objectMapper, String loginToken, AttendingPostRequest apr) throws Exception {
        MockHttpServletResponse eventRSVPResponse = mockMvc
            .perform(
                post("/events/attending")
                    .header("x-session-token", "Bearer " + loginToken)
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        objectMapper.writeValueAsString(apr)
                            )
                    )
            .andReturn()
            .getResponse();
        assertTrue(eventRSVPResponse.getStatus() >= 200 && eventRSVPResponse.getStatus() < 300);
    }

    /**
     * DOES NOT WORK. HTTP Controller is a stub
     * @param mockMvc Http mock
     * @param objectMapper Object mapper configured for our date time preferences
     * @param loginToken User login token
     * @throws Exception Variety of http exceptions
     */
    public static void GetAttending(MockMvc mockMvc, ObjectMapper objectMapper, String loginToken) throws Exception {
        MockHttpServletResponse eventAttendingResponse = mockMvc
            .perform(
                get("/events/attending")
                    .header("x-session-token", "Bearer " + loginToken)
                    )
            .andReturn()
            .getResponse();
        assertTrue(eventAttendingResponse.getStatus() >= 200 && eventAttendingResponse.getStatus() < 300);

    }

    public static String GetFirstMessageFromFirstChat(MockMvc mockMvc, ObjectMapper objectMapper, String loginToken) throws Exception {
        MockHttpServletResponse ChatsGetResponse = mockMvc
            .perform(
                get("/chats/")
                    .header("x-session-token", "Bearer " + loginToken)
                    )
            .andReturn()
            .getResponse();
        assertTrue(ChatsGetResponse.getStatus() >= 200 && ChatsGetResponse.getStatus() < 300);
        SimpleChat[] chats = objectMapper.readValue(ChatsGetResponse.getContentAsByteArray(), SimpleChat[].class);
        assertNotEquals(0, chats.length);

        MockHttpServletResponse ChatIdGetMessagesResponse = mockMvc
            .perform(
                get(String.format("/chats/%s/messages", chats[0].getChatId().toString()))
                    .header("x-session-token", "Bearer " + loginToken)
                    )
            .andReturn()
            .getResponse();
        assertTrue(ChatIdGetMessagesResponse.getStatus() >= 200 && ChatIdGetMessagesResponse.getStatus() < 300);
        MessageDTO[] messages = objectMapper.readValue(ChatIdGetMessagesResponse.getContentAsByteArray(), MessageDTO[].class);
        assertNotEquals(0, messages.length);
        return messages[0].getMessage();

    }

    public static void MassMessage(MockMvc mockMvc, ObjectMapper objectMapper, String loginToken, UUID eventId, String message) throws Exception {
        MockHttpServletResponse MassMessageResponse = mockMvc
            .perform(
                post(String.format("/events/%s/message", eventId.toString()))
                    .header("x-session-token", "Bearer " + loginToken)
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        objectMapper.writeValueAsString(new EventMassMessage().message(message))
                            )
                    )
            .andReturn()
            .getResponse();
        assertTrue(MassMessageResponse.getStatus() >= 200 && MassMessageResponse.getStatus() < 300);

    }

}
