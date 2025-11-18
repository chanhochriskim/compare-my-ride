package com.boilertickets.comments;

import com.boilertickets.model.Comment;

import java.util.List;
import java.util.UUID;

/**
 * Abstract DB layer for comments.
 *
 * Implementations (e.g. CommentDBPostgres) are responsible for
 * talking to the underlying database.
 */
public abstract class CommentDB {

    /**
     * Returns all non-deleted comments for the given event, ordered by creation time
     */
    public abstract List<Comment> getCommentsForEvent(UUID eventId);

    /**
     * Inserts a new comment for the given event and user.
     *
     * @param eventId the event the comment is attached to
     * @param userId  the author of the comment
     * @param content the text content of the comment
     * @return the created Comment (with generated commentId, timestamps, etc.)
     */
    public abstract Comment addComment(UUID eventId, UUID userId, String content);

    /**
     * Soft-deletes a comment by setting is_deleted = TRUE.
     * implementations can enforce that only the owning user
     *
     * @param commentId the comment to delete
     * @param userId    the user attempting the delete
     * @return true if a row was updated, false if nothing matched / not allowed
     */
    public abstract boolean softDeleteComment(UUID commentId, UUID userId);
}
