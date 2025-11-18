// // model class for comments --> defines data & constructor including ResultSet
// package com.boilertickets.model;

// import java.sql.ResultSet; // converts db results (resultset) into Comment objects
// import java.sql.SQLException;
// import java.time.OffsetDateTime;
// import java.util.UUID;

// public class Comment {

//     public Comment() {
//     } // default constructor

//     private UUID commentId;
//     private UUID eventId;
//     private String eventTitle; // temporary bridge field (user story #5 related)
//     private String username;
//     private String content;
//     private OffsetDateTime createdAt;

//     // used when a new comment is created by user (frontend sends POST) ex: in commentAPI, when someone posts a comment.
//     public Comment(UUID eventId, String username, String content) {
//         this.commentId = UUID.randomUUID();
//         this.eventId = eventId;
//         this.username = username;
//         this.content = content;
//         this.createdAt = OffsetDateTime.now();
//     }

//     // temporary eventTitle constructor (user story #5 related)
//     public Comment(String eventTitle, String username, String content) {
//         this.commentId = UUID.randomUUID();
//         this.eventTitle = eventTitle;
//         this.username = username;
//         this.content = content;
//         this.createdAt = OffsetDateTime.now();
//     }

//     // used when reading comments from db, ex: in CommentDBPostgres when we do a SELECT query 
//     public Comment(ResultSet rs) throws SQLException {
//         this.commentId = (UUID) rs.getObject("comment_id");
//         this.eventId = (UUID) rs.getObject("event_id");
//         this.username = rs.getString("username");
//         this.content = rs.getString("content"); // content = text basically just fyi 
//         this.createdAt = rs.getObject("created_at", OffsetDateTime.class);
//     }

//     // --> followings are all getters
//     public UUID getCommentId() {
//         return commentId;
//     }

//     public UUID getEventId() {
//         return eventId;
//     }

//     // getter for event Title. 
//     public String getEventTitle() {
//         return eventTitle;
//     }

//     public String getUsername() {
//         return username;
//     }

//     public String getContent() {
//         return content;
//     }

//     public OffsetDateTime getCreatedAt() {
//         return createdAt;
//     }
// }