package com.boilertickets;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.beans.factory.annotation.Autowired;
import static org.junit.jupiter.api.Assertions.*;

import com.boilertickets.events.EventDB;
import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.model.Event;

import java.sql.Connection;
import java.time.OffsetDateTime;
import java.util.UUID;

@SpringBootTest
class BoilerticketsApiApplicationTests {



    @TestConfiguration
    static class TestConfig {
        // Additional test-specific beans can be defined here if needed
        @Bean
        public EventDB eventDB() {
            return EventDB.getConnection().get();
        }    
    }

    @Autowired
    private EventDB eventDB;

    @Test
    void testInsertions() {
        EventCreate eventCreate = new EventCreate("Test Event", false, OffsetDateTime.now());
        Event event = new Event(eventCreate);
        UUID ownerId = UUID.randomUUID();

        eventDB.createEvent(ownerId, event);

        Event retrievedEvent = eventDB.getEventById(event.getEventId()).orElse(null);
        assertNotNull(retrievedEvent);
        assertEquals("Test Event", retrievedEvent.getName());
    }

	  @Test
    void testDeletion() {
        EventCreate eventCreate = new EventCreate("Test Event", false, OffsetDateTime.now());
        Event event = new Event(eventCreate);
        UUID ownerId = UUID.randomUUID();

        eventDB.createEvent(ownerId, event);
        eventDB.deleteEvent(ownerId, event.getEventId());


        Event retrievedEvent = eventDB.getEventById(event.getEventId()).orElse(null);
        assertNull(retrievedEvent);
    }

    @Test
    void testModify() {
        EventCreate eventCreate = new EventCreate("Test Event", false, OffsetDateTime.now());
        Event event = new Event(eventCreate);
        UUID ownerId = UUID.randomUUID();

        eventDB.createEvent(ownerId, event);

        OffsetDateTime newTime = OffsetDateTime.now();
        eventDB.modifyEventDateTime(event.getEventId(), newTime);

        Location newLocation = new Location();
        newLocation.setLatitude(40.4237);
        newLocation.setLongitude(-86.9212);
        eventDB.modifyEventLocation(event.getEventId(), newLocation);

        eventDB.modifyEventName(event.getEventId(), "modified name");
        eventDB.modifyDescription(event.getEventId(), "modified description");
        eventDB.modifyTicketCount(event.getEventId(), 500);

        Event modifiedEvent = eventDB.getEventByID(event.getEventId()).orElse(null);
        assertNotNull(modifiedEvent);
        assertEquals("modified name", modifiedEvent.getName());
        assertEquals("modified description", modifiedEvent.getDescription());
        assertEquals(500, modifiedEvent.getInternalTicketCount());
        assertNotNull(modifiedEvent.getDateTime());
    }
}
