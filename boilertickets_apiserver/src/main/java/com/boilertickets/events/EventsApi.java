package com.boilertickets.events;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.boilertickets.events.api.AttendingApi;
import com.boilertickets.events.api.EventIdApi;
import com.boilertickets.events.api.model.Event;
import com.boilertickets.events.api.model.EventCreate;
import com.boilertickets.model.EventDTO;
import com.boilertickets.events.Util;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/events")
public class EventsApi implements com.boilertickets.events.api.EventsApi, AttendingApi, EventIdApi {
    Logger l = LoggerFactory.getLogger(EventsApi.class);
    @Override
    public ResponseEntity<List<Event>> eventsGet(@Valid String q, @Valid Double lat, @Valid Double lon,
            @Valid Integer radiusMeters, @Valid OffsetDateTime startDate, @Valid OffsetDateTime endDate) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'eventsGet'");
    }

    @Override
    public ResponseEntity<Event> eventsPost(@Valid EventCreate eventCreate) {
        EventDTO e = Util.validateEventCreate(eventCreate);

        Optional<String> operr =  EventDB.saveEvent(e);
        if (operr.isPresent()) {
            l.error(operr.get());
            return ResponseEntity.status(400).body(null);
        }
        return ResponseEntity.status(201).body(new Event(e));
        
    }

    @Override
    public ResponseEntity<Void> eventIdDelete(UUID eventId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'eventIdDelete'");
    }

    @Override
    public ResponseEntity<Event> eventIdGet(UUID eventId) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'eventIdGet'");
    }

    @Override
    public ResponseEntity<Void> eventIdPatch(UUID eventId, @Valid EventCreate eventCreate) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'eventIdPatch'");
    }

    @Override
    public ResponseEntity<List<Event>> attendingGet() {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'attendingGet'");
    }

    
}