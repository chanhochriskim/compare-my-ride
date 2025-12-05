package com.boilertickets.chat;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.UUID;

import com.boilertickets.chats.api.model.MessageDTO;
import com.boilertickets.chats.api.model.SimpleChat;

public class Util {

    public static SimpleChat toSimpleChat(ResultSet results) throws SQLException {
        return new SimpleChat(
                (UUID) results.getObject("user_id_1"),
                (UUID) results.getObject("user_id_2"))
                .chatId((UUID) results.getObject("chat_id"));
    }

    public static MessageDTO toMessageDTO(ResultSet results) throws SQLException {
        return new MessageDTO(
                (UUID) results.getObject("chat_id"),
                (UUID) results.getObject("sender_id"),
                results.getString("message"))
                .recieverId((UUID) results.getObject("reciever_id"))
                .timestamp(results.getObject("created_at", OffsetDateTime.class));
    }
}
