package com.boilertickets.history;

import com.boilertickets.history.api.HistoryApi;
import com.boilertickets.model.User;
import com.boilertickets.Util;

import org.slf4j.Logger;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;

@RestController
public class HistoryController implements HistoryApi {
    Logger l = org.slf4j.LoggerFactory.getLogger(HistoryController.class);
    private static HistoryDB historyDB = HistoryDBPostgres.getInstance().orElse(null);

    @Override
    public ResponseEntity<List<String>> historyFriendsAttendedEventsGet() {
        l.info("In GET /history/friends/attended-events");
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            l.error("Unauthenticated user");
            return ResponseEntity.status(401).build();
        }
        User currentUser = opUser.get();
        l.info(String.format("Getting friends attended events for userid %s", currentUser.getUserId()));
        if (historyDB != null) {
            List<String> eventIds = historyDB.getFriendsAttendedEvents(currentUser.getUserId());
            return ResponseEntity.ok(eventIds);
        } else {
            l.error("Could not build db connection");
            return ResponseEntity.status(501).build();
        }
    }
}