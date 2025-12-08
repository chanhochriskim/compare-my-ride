// package com.boilertickets.comments;
//
// import java.util.List;
// import java.util.Optional;
// import java.util.UUID;
//
// import org.slf4j.Logger;
// import org.slf4j.LoggerFactory;
// import org.springframework.http.HttpStatus;
// import org.springframework.http.ResponseEntity;
// import org.springframework.web.bind.annotation.DeleteMapping;
// import org.springframework.web.bind.annotation.GetMapping;
// import org.springframework.web.bind.annotation.PathVariable;
// import org.springframework.web.bind.annotation.PostMapping;
// import org.springframework.web.bind.annotation.RequestBody;
// import org.springframework.web.bind.annotation.RequestMapping;
// import org.springframework.web.bind.annotation.RestController;
//
// import com.boilertickets.Util;
// import com.boilertickets.model.Comment;
// import com.boilertickets.model.User;
//
// import jakarta.validation.Valid;
//
// @RestController
// @RequestMapping("/events") // same base as EventsApi
// public class CommentApi {
//
//     Logger l = LoggerFactory.getLogger(CommentApi.class);
//
//     // We let Spring inject the CommentDB (backed by CommentDBPostgres)
//     private final CommentDB commentDB;
//
//     public CommentApi(CommentDB commentDB) {
//         this.commentDB = commentDB;
//     }
//
//     // ----- DTOs for requests -----
//
//     public static class NewCommentRequest {
//         public String content;
//
//         public NewCommentRequest() {}
//     }
//
//     // For delete we don't actually need fields if we use the authenticated user.
//
//     // ----- Endpoints -----
//
//     /**
//      * GET /events/{eventId}/comments
//      * Returns all non-deleted comments for an event.
//      */
//     @GetMapping("/{eventId}/comments")
//     public ResponseEntity<List<Comment>> getCommentsForEvent(@PathVariable("eventId") UUID eventId) {
//         Optional<User> opUser = Util.getCurrentUser();
//         if (opUser.isEmpty()) {
//             l.error("Unauthenticated user in getCommentsForEvent");
//             return ResponseEntity.status(501).build();
//         }
//
//         if (commentDB == null) {
//             l.error("CommentDB not available in getCommentsForEvent");
//             return ResponseEntity.status(501).build();
//         }
//
//         List<Comment> comments = commentDB.getCommentsForEvent(eventId);
//         // Consistent with other endpoints: OK with [] if none
//         return ResponseEntity.ok(comments);
//     }
//
//     /**
//      * POST /events/{eventId}/comments
//      * Creates a new comment for the given event by the current authenticated user.
//      */
//     @PostMapping("/{eventId}/comments")
//     public ResponseEntity<Comment> addComment(@PathVariable("eventId") UUID eventId,
//                                               @Valid @RequestBody NewCommentRequest request) {
//         Optional<User> opUser = Util.getCurrentUser();
//         if (opUser.isEmpty()) {
//             l.error("Unauthenticated user in addComment");
//             return ResponseEntity.status(501).build();
//         }
//         User u = opUser.get();
//
//         if (commentDB == null) {
//             l.error("CommentDB not available in addComment");
//             return ResponseEntity.status(501).build();
//         }
//
//         if (request == null || request.content == null || request.content.trim().isEmpty()) {
//             l.warn("Empty comment content for user {}", u.getUserId());
//             return ResponseEntity.badRequest().build();
//         }
//
//         Comment created = commentDB.addComment(eventId, u.getUserId(), request.content);
//         if (created == null) {
//             // DB insert failed
//             return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
//         }
//
//         return ResponseEntity.status(HttpStatus.CREATED).body(created);
//     }
//
//     /**
//      * DELETE /events/{eventId}/comments/{commentId}
//      * Soft-deletes a comment if it belongs to the current user (or user has permission).
//      */
//     @DeleteMapping("/{eventId}/comments/{commentId}")
//     public ResponseEntity<Void> deleteComment(@PathVariable("eventId") UUID eventId,
//                                               @PathVariable("commentId") UUID commentId) {
//         Optional<User> opUser = Util.getCurrentUser();
//         if (opUser.isEmpty()) {
//             l.error("Unauthenticated user in deleteComment");
//             return ResponseEntity.status(501).build();
//         }
//         User u = opUser.get();
//
//         if (commentDB == null) {
//             l.error("CommentDB not available in deleteComment");
//             return ResponseEntity.status(501).build();
//         }
//
//         boolean deleted = commentDB.softDeleteComment(commentId, u.getUserId());
//         if (!deleted) {
//             // Could be not found or not owned by this user → 403 to match your style
//             return ResponseEntity.status(403).build();
//         }
//
//         return ResponseEntity.noContent().build();
//     }
// }
