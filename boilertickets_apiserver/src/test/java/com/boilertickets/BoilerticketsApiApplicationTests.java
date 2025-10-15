package com.boilertickets;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.beans.factory.annotation.Autowired;
import static org.junit.jupiter.api.Assertions.*;

import com.boilertickets.auth.services.AuthDBConn;
import com.boilertickets.auth.services.AuthDBPostgres;
import com.boilertickets.events.EventDB;
import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.model.Event;

import java.sql.Connection;
import java.time.OffsetDateTime;
import java.util.Optional;
import java.util.UUID;

// @ActiveProfiles(value = "test")
// @AutoConfigureMockMvc(addFilters = false)
// @SpringBootTest
class BoilerticketsApiApplicationTests {

    // @TestConfiguration
    // static class TestConfig {
    //     public TestConfig(AuthDBPostgres userRepository) {
    //         this.userRepository = userRepository;
    //     }

    //     private final AuthDBConn userRepository;

    //     // Additional test-specific beans can be defined here if needed
    //     @Bean
    //     public EventDB eventDB() {
    //         return EventDBPostgres.getInstance().get();
    //     }

    //     @Bean
    //     UserDetailsService mockUserDetailsService() {
    //         return username -> userRepository.getUserByEmail(username)
    //                 .orElseThrow(() -> new UsernameNotFoundException("User not found"));
    //     }

    //     @Bean
    //     BCryptPasswordEncoder mockPasswordEncoder() {
    //         return new BCryptPasswordEncoder();
    //     }

    //     @Bean
    //     public AuthenticationManager mockAuthenticationManager(AuthenticationConfiguration config) throws Exception {
    //         return config.getAuthenticationManager();
    //     }

    //     @Bean
    //     AuthenticationProvider mockAuthenticationProvider() {
    //         DaoAuthenticationProvider authProvider = new DaoAuthenticationProvider(mockUserDetailsService());
    //         authProvider.setPasswordEncoder(mockPasswordEncoder());

    //         return authProvider;
    //     }
    // }

    // @Autowired
    // private EventDB eventDB;

    // @Test
    // void testInsertions() {
    //     EventCreate eventCreate = new EventCreate("Test Event", false, OffsetDateTime.now());
    //     Event event = new Event(eventCreate);
    //     UUID ownerId = UUID.randomUUID();

    //     Optional<Event> opEvent = eventDB.createEvent(ownerId, event);
    //     assertEquals(true, opEvent.isPresent());
    //     assertNotNull(opEvent.get());
    //     assertEquals("Test Event", opEvent.get().getName());
    //     Event retrievedEvent = eventDB.getEventByID(event.getEventId()).orElse(null);
    //     assertNotNull(retrievedEvent);
    //     assertEquals("Test Event", retrievedEvent.getName());
    // }

    // @Test
    // void testDeletion() {
    //     EventCreate eventCreate = new EventCreate("Test Event", false, OffsetDateTime.now());
    //     Event event = new Event(eventCreate);
    //     UUID ownerId = UUID.randomUUID();

    //     eventDB.createEvent(ownerId, event);
    //     eventDB.deleteEvent(ownerId, event.getEventId());

    //     Event retrievedEvent = eventDB.getEventByID(event.getEventId()).orElse(null);
    //     assertNull(retrievedEvent);
    // }

    // @Test
    // void testModify() {
    //     EventCreate eventCreate = new EventCreate("Test Event", false, OffsetDateTime.now());
    //     Event event = new Event(eventCreate);
    //     UUID ownerId = UUID.randomUUID();

    //     eventDB.createEvent(ownerId, event);

    //     OffsetDateTime newTime = OffsetDateTime.now();
    //     eventDB.modifyEventDateTime(event.getEventId(), newTime);

    //     Location newLocation = new Location();
    //     newLocation.setLatitude(40.4237);
    //     newLocation.setLongitude(-86.9212);
    //     eventDB.modifyEventLocation(event.getEventId(), newLocation);

    //     eventDB.modifyEventName(event.getEventId(), "modified name");
    //     eventDB.modifyDescription(event.getEventId(), "modified description");
    //     eventDB.modifyTicketCount(event.getEventId(), 500);

    //     Event modifiedEvent = eventDB.getEventByID(event.getEventId()).orElse(null);
    //     assertNotNull(modifiedEvent);
    //     assertEquals("modified name", modifiedEvent.getName());
    //     assertEquals("modified description", modifiedEvent.getDescription());
    //     assertEquals(500, modifiedEvent.getInternalTicketCount());
    //     assertNotNull(modifiedEvent.getDateTime());
    // }
}
