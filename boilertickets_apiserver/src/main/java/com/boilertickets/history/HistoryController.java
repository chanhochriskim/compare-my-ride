package com.boilertickets.history;

import com.boilertickets.history.api.HistoryApi;
import com.boilertickets.model.User;

import org.slf4j.Logger;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
public class HistoryController implements HistoryApi {
    Logger l = org.slf4j.LoggerFactory.getLogger(HistoryController.class);
    private static HistoryDB historyDB = HistoryDBPostgres.getInstance().orElse(null);

    @Override
    public ResponseEntity<List<String>> historyFriendsAttendedEventsGet() {
        l.info("In GET /history/friends/attended-events");
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        User currentUser = (User) authentication.getPrincipal();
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