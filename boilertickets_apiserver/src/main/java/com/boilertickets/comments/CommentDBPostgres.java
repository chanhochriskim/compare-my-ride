// // SQL logic -- JDBC logic for INSERT / SELECT (from commentDB abstract class)
// package com.boilertickets.comments;

// import java.sql.Connection;
// import java.sql.DriverManager;
// import java.sql.PreparedStatement;
// import java.sql.ResultSet;
// import java.sql.SQLException;
// import java.util.ArrayList;
// import java.util.List;
// import java.util.Optional;
// import java.util.UUID;

// import org.slf4j.Logger;
// import org.springframework.stereotype.Repository;

// import com.boilertickets.model.Comment;

// @Repository
// public class CommentDBPostgres extends CommentDB {

//     // Logger for debugging / monitoring
//     Logger l = org.slf4j.LoggerFactory.getLogger(CommentDBPostgres.class);

//     // Connection details (same pattern used in EventDBPostgres)
//     private static String url = "jdbc:postgresql://localhost:5432";
//     private static String database = System.getenv("PGDATABASE");
//     private static String password = System.getenv("PGPASSWORD");
//     private static String user = System.getenv("PGUSER");

//     private static final String INSERT_COMMENT
//             = "INSERT INTO comments (comment_id, event_id, username, content, created_at) VALUES (?, ?, ?, ?, ?)";
//     private static final String SELECT_COMMENTS
//             = "SELECT * FROM comments WHERE event_id = ? ORDER BY created_at ASC";

//     private static CommentDBPostgres instance = null;

//     public static Optional<CommentDB> getInstance() {
//         if (instance == null) {
//             instance = new CommentDBPostgres();
//         }
//         return Optional.of(instance);
//     }

//     private static Connection getConnection() throws SQLException {
//         String dbUrl = url + "/" + database;
//         return DriverManager.getConnection(dbUrl, user, password);
//     }

//     // abstract methods from CommentDB
//     @Override
//     public List<Comment> getCommentsForEvent(UUID eventId) {
//         List<Comment> comments = new ArrayList<>();
//         try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(SELECT_COMMENTS)) {

//             ps.setObject(1, eventId);
//             ResultSet rs = ps.executeQuery();

//             while (rs.next()) {
//                 comments.add(new Comment(rs));
//             }
//             l.info("Fetched {} comments for event {}", comments.size(), eventId);
//         } catch (SQLException e) {
//             l.error("Error fetching comments for event {}", eventId, e);
//         }
//         return comments;
//     }

//     @Override
//     public Optional<Comment> createComment(Comment comment) {
//         try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(INSERT_COMMENT)) {

//             ps.setObject(1, comment.getCommentId());
//             ps.setObject(2, comment.getEventId());
//             ps.setString(3, comment.getUsername());
//             ps.setString(4, comment.getContent());
//             ps.setObject(5, comment.getCreatedAt());

//             ps.executeUpdate();
//             l.info("Inserted comment {} for event {}", comment.getCommentId(), comment.getEventId());
//             return Optional.of(comment);

//         } catch (SQLException e) {
//             if ("23503".equals(e.getSQLState())) { // foreign key violation
//                 l.warn("Invalid event_id {} for comment {}", comment.getEventId(), comment.getCommentId());
//             } else {
//                 l.error("Error inserting comment", e);
//             }
//             return Optional.empty();
//         }
//     }
// }