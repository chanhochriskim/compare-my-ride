package com.boilertickets;

import java.sql.Connection;
import java.sql.ResultSet;
import java.time.OffsetDateTime;
import java.util.Base64;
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

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;
import com.boilertickets.auth.services.AuthDBPostgres;
import com.boilertickets.auth.services.AuthService;
import com.boilertickets.events.api.model.EventSearchDTO;
import com.boilertickets.events.api.model.EventSearchSaveDTO;
import com.boilertickets.events.api.model.SearchesGet200Response;
import com.fasterxml.jackson.databind.ObjectMapper;

// @ActiveProfiles(value = "test")
// @AutoConfigureMockMvc(addFilters = false)
@SpringBootTest
@AutoConfigureMockMvc
class BoilerticketsApiApplicationTests {
    Logger logger = Logger.getLogger(BoilerticketsApiApplicationTests.class.getName());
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
    // @Test
    // @Order(1)
    // void register() throws Exception {
    // ObjectMapper objectMapper = new ObjectMapper();
    // UserCreate userCreate = new UserCreate(testUserEmail, testUserPassword,
    // testUserFirstName, testUserLastName,
    // testUserUsername);
    // String jsonUserCreate = objectMapper.writeValueAsString(userCreate);
    // this.mockMvc.perform(post("/auth/register").contentType(MediaType.APPLICATION_JSON).content(jsonUserCreate))
    // .andExpect(status().isOk());
    // }

    // @Test
    // @Order(2)
    // void loginWithoutVerifying() throws Exception {
    // AuthService.test = true;
    // ObjectMapper objectMapper = new ObjectMapper();
    // AuthRequest authRequest = new AuthRequest("registertest@boilertickets.com",
    // "securepassword");
    // String jsonAuthRequest = objectMapper.writeValueAsString(authRequest);
    // this.mockMvc.perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON).content(jsonAuthRequest))
    // .andExpect(status().is(greaterThan(399)));
    // }

    // @Test
    // @Order(3)
    // void verifyEmail() throws Exception {
    // String verificationCode = getVerificationCode();
    // // The password hash is used as the verification code
    // this.mockMvc.perform(get("/auth/verify?token=" +
    // verificationCode)).andExpect(status().isOk());
    // assertTrue(checkUserVerified(testUserEmail));
    // }

    // @Test
    // @Order(4)
    // void testAttempt() throws Exception {
    // this.mockMvc.perform(get("/events/friends/attending")).andDo(((mvcResult) ->
    // {
    // String responseContent = mvcResult.getResponse().getContentAsString();
    // // logger.info("Response Content: " + responseContent);
    // })).andDo((response) -> {
    // // logger.info("Response Status: " + response.getResponse().getStatus());
    // });
    // }

    // @Test
    // @Order(5)
    // void testTearDown() throws Exception {
    // // Clean up test user
    // Connection conn = AuthDBPostgres.getConnection()
    // .orElseThrow(() -> new Exception("Failed to get DB connection"));
    // String deleteQuery = String.format("DELETE FROM users WHERE email = '%s';",
    // "registertest@boilertickets.com");
    // conn.createStatement().executeUpdate(deleteQuery);
    // }

    // // Retrieve the verification code from the database for the test user
    // String getVerificationCode() throws Exception {
    // Connection conn = AuthDBPostgres.getConnection()
    // .orElseThrow(() -> new Exception("Failed to get DB connection"));
    // String selectQuery = String.format("SELECT password_hash FROM users WHERE
    // email = '%s';", testUserEmail);
    // ResultSet result = conn.createStatement().executeQuery(selectQuery);
    // if (result.next()) {
    // String verificationCode = Base64.getUrlEncoder().withoutPadding()
    // .encodeToString(result.getBytes("password_hash"));
    // logger.info("Hash from DB: " + result.getString("password_hash"));
    // logger.info("Verification Code: " + verificationCode);
    // return verificationCode;
    // } else {
    // throw new Exception("Test user not found in database");
    // }
    // }

    // @Test
    // void localTest() throws Exception {
    //     // Simple test to check DB connection works
    //     mockMvc.perform(post("/auth/login"));
    //     ObjectMapper objectMapper = new ObjectMapper()
    //             .registerModule(new com.fasterxml.jackson.datatype.jsr310.JavaTimeModule());
    //     AuthRequest authRequest = new AuthRequest("chrisEvans@gmail.com", "Googlele");
    //     String jsonAuthRequest = objectMapper.writeValueAsString(authRequest);
    //     ResultActions resultActs = this.mockMvc
    //             .perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON).content(jsonAuthRequest));
    //     String responseString = resultActs.andReturn().getResponse().getContentAsString();
    //     logger.log(Level.INFO, "Login response: {0}", responseString);
    //     // Extract token from response
    //     // Assuming response is like: {"message":"<token>"}
    //     loginToken = objectMapper.readTree(responseString).get("message").asText();

    //     // Executing empty search
    //     EventSearchDTO searchBody = new EventSearchDTO()
    //             .searchQuery("testQuery")
    //             .latitude(0.0)
    //             .longitude(0.0)
    //             .searchRadiusMeters(20)
    //             .startDate(OffsetDateTime.now().plusDays(2))
    //             .endDate(OffsetDateTime.now().plusDays(4))
    //             .saved(false);
    //     String jsonSearch = objectMapper.writeValueAsString(searchBody);
    //     MvcResult result = mockMvc.perform(get("/events").header("X-Session-Token", "Bearer " + loginToken)
    //             .contentType(MediaType.APPLICATION_JSON).content(jsonSearch)).andReturn();

    //     String resBody = result.getResponse().getContentAsString();
    //     logger.log(Level.INFO, "Search response:\n\t{0}", resBody);

    //     // listing searches
    //     MockHttpServletResponse resp = mockMvc
    //             .perform(get("/events/searches").header("X-Session-Token", "Bearer " + loginToken)).andReturn()
    //             .getResponse();
    //     String respString = resp.getContentAsString();
    //     logger.log(Level.INFO, "SearchList: \n\t{0}", respString);
    //     SearchesGet200Response respObj = objectMapper.readValue(respString, SearchesGet200Response.class);
    //     OffsetDateTime createdAt = respObj.getRecentUnsavedSearches().get(0).getCreatedAt();

    //     // save most recent search
    //     EventSearchSaveDTO searchSaveDTO = new EventSearchSaveDTO().createdAt(createdAt);
    //     String jsonSearchSaveDTO = objectMapper.writeValueAsString(searchSaveDTO);
    //     MockHttpServletResponse searchSaveResp = mockMvc
    //             .perform(post("/events/searches/saved").header("X-Session-Token", "Bearer " + loginToken)
    //                     .contentType(MediaType.APPLICATION_JSON).content(jsonSearchSaveDTO))
    //             .andReturn().getResponse();

    //     // list searches again
    //     resp = mockMvc.perform(get("/events/searches").header("X-Session-Token", "Bearer " + loginToken)).andReturn()
    //             .getResponse();
    //     respString = resp.getContentAsString();
    //     logger.log(Level.INFO, "SearchList: \n\t{0}", respString);

    //     // unsave previously saved search
    //     EventSearchSaveDTO searchUnsaveDTO = new EventSearchSaveDTO().createdAt(createdAt);
    //     String jsonSearchUnsaveDTO = objectMapper.writeValueAsString(searchUnsaveDTO);
    //     MockHttpServletResponse searchUnsaveResp = mockMvc
    //             .perform(delete("/events/searches/saved").header("X-Session-Token", "Bearer " + loginToken)
    //                     .contentType(MediaType.APPLICATION_JSON).content(jsonSearchUnsaveDTO))
    //             .andReturn().getResponse();

    //     // list searches again
    //     resp = mockMvc.perform(get("/events/searches").header("X-Session-Token", "Bearer " + loginToken)).andReturn()
    //             .getResponse();
    //     respString = resp.getContentAsString();
    //     logger.log(Level.INFO, "SearchList: \n\t{0}", respString);
    // }

    // boolean checkUserVerified(String email) throws Exception {
    // Connection conn = AuthDBPostgres.getConnection()
    // .orElseThrow(() -> new Exception("Failed to get DB connection"));
    // String selectQuery = String.format("SELECT account_verified FROM users WHERE
    // email = '%s';", email);
    // ResultSet result = conn.createStatement().executeQuery(selectQuery);
    // if (result.next()) {
    // return result.getBoolean("account_verified");
    // } else {
    // throw new Exception("Test user not found in database");
    // }
    // }
}