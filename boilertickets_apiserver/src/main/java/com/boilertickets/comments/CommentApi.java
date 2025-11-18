// package com.boilertickets.comments;

// import java.util.List;
// import java.util.Optional;
// import java.util.UUID;
// import org.slf4j.Logger;
// import org.slf4j.LoggerFactory;
// import org.springframework.http.ResponseEntity;
// import org.springframework.web.bind.annotation.*;

// import com.boilertickets.model.Comment;
// import com.boilertickets.events.EventDBPostgres;
// import com.boilertickets.model.Event;

// @RestController
// @RequestMapping("/comments")
// public class CommentApi {

//     private static final Logger l = LoggerFactory.getLogger(CommentApi.class);
//     private static final CommentDB commentDB = CommentDBPostgres.getInstance().orElse(null);
//     private static final EventDBPostgres eventDB = (EventDBPostgres) EventDBPostgres.getInstance().orElse(null);

//     // GET /comments/{eventTitle}
//     @GetMapping("/{eventTitle}")
//     public ResponseEntity<List<Comment>> getComments(@PathVariable String eventTitle) {
//         if (commentDB == null || eventDB == null) {
//             l.error("Database connection not initialized");
//             return ResponseEntity.status(500).build();
//         }

//         try {
//             // Look up event_id first by eventTitle
//             Optional<Event> eventOpt = eventDB.getEventByTitle(eventTitle);
//             if (eventOpt.isEmpty()) {
//                 return ResponseEntity.notFound().build();
//             }

//             UUID eventId = eventOpt.get().getEventID();
//             List<Comment> comments = commentDB.getCommentsForEvent(eventId);
//             return ResponseEntity.ok(comments);

//         } catch (Exception e) {
//             l.error("Error fetching comments for {}", eventTitle, e);
//             return ResponseEntity.status(500).build();
//         }
//     }

//     // POST /comments
//     @PostMapping
//     public ResponseEntity<Comment> createComment(@RequestBody Comment req) {
//         if (commentDB == null || eventDB == null) {
//             l.error("Database connection not initialized");
//             return ResponseEntity.status(500).build();
//         }

//         if (req.getContent() == null || req.getContent().trim().isEmpty()) {
//             return ResponseEntity.badRequest().build();
//         }

//         try {
//             // Look up event_id first by title
//             Optional<Event> eventOpt = eventDB.getEventByTitle(req.getEventTitle());
//             if (eventOpt.isEmpty()) {
//                 return ResponseEntity.notFound().build();
//             }

//             UUID eventId = eventOpt.get().getEventID();
//             Comment newComment = new Comment(eventId, req.getUsername(), req.getContent());
//             Optional<Comment> created = commentDB.createComment(newComment);

//             return created
//                     .map(ResponseEntity::ok)
//                     .orElseGet(() -> ResponseEntity.status(500).build());

//         } catch (Exception e) {
//             l.error("Error creating comment", e);
//             return ResponseEntity.status(500).build();
//         }
//     }
// }