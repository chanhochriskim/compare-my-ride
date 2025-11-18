// // Abstract DB Interface, delcaring methods (defining what the DB can do with comments)
// package com.boilertickets.comments;

// import java.util.List;
// import java.util.Optional;
// import java.util.UUID;

// import org.springframework.stereotype.Repository;

// import com.boilertickets.model.Comment;

// @Repository
// public abstract class CommentDB {

//     /**
//      * Used to obtain a singleton instance of the database implementation.
//      */
//     public static Optional<CommentDB> getInstance() {
//         return Optional.empty();
//     }

//     /**
//      * Returns all comments associated with a given event.
//      * @param eventId The event whose comments should be fetched.
//      * @return A list of Comment objects.
//      */
//     public abstract List<Comment> getCommentsForEvent(UUID eventId);

//     /**
//      * Inserts a new comment into the database.
//      * @param comment The Comment object to be created.
//      * @return The newly created Comment wrapped in Optional.
//      */
//     public abstract Optional<Comment> createComment(Comment comment);
    
// }
//             // Verify event exists
//             Optional<Event> eventOpt = eventDB.getEventById(req.getEventId());
//             if (eventOpt.isEmpty()) {
//                 return ResponseEntity.badRequest().build();
//             }

//             Comment newComment = commentDB.createComment(req).orElseThrow();
//             return ResponseEntity.ok(newComment);

//         } catch (Exception e) {
//             l.error("Error creating comment for event {}", req.getEventId(), e);
//             return ResponseEntity.status(500).build();
//         }
//     }
// }