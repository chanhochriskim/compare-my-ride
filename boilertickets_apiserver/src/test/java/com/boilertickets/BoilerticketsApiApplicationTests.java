package com.boilertickets;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
 
import org.springframework.beans.factory.annotation.Autowired;
import static org.junit.jupiter.api.Assertions.*;

import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.events.api.model.Location;
import com.boilertickets.model.Event;

import java.time.OffsetDateTime;
import java.util.UUID;

@SpringBootTest
class BoilerticketsApiApplicationTests {

	@Test
	void contextLoads() {
	}
/*
	@Autowired
    private EventDBPostgres eventDB;
*/
    @Test
    void testInsertions() {
        EventCreate eventCreate = new EventCreate("Test Event", false, OffsetDateTime.now());
        Event event = new Event(eventCreate);
        UUID ownerId = UUID.randomUUID();

        eventDB.createEvent(ownerId, event);

        Event retrievedEvent = eventDB.getEventByID(event.getEventId()).orElse(null);
        assertNotNull(retrievedEvent);
        assertEquals("Test Event", retrievedEvent.getName());
    }

}
