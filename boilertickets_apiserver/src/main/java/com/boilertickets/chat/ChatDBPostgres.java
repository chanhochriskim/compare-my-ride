package com.boilertickets.chat;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.boilertickets.chats.api.model.MessageDTO;
import com.boilertickets.chats.api.model.SimpleChat;

@Repository
public class ChatDBPostgres {

    private static String url = "jdbc:postgresql://localhost:5432";
    private static String database = System.getenv("PGDATABASE");
    private static String password = System.getenv("PGPASSWORD");
    private static String user = System.getenv("PGUSER");
    private static Logger log = LoggerFactory.getLogger(ChatDBPostgres.class);

    private static Connection getConnection() throws SQLException {
        String dbUrl = url + "/" + database;
        return DriverManager.getConnection(dbUrl, user, password);
    }

    private static final String insertChat = "insert into chats (user_id_1, user_id_2) values (GREATEST(?::UUID, ?::UUID), LEAST(?::UUID, ?::UUID)";
    private static final String insertMessage = "insert into messages (sender_id, reciever_id, message, chat_id) values (?::UUID, ?::UUID, ?, ?::UUID) returning created_at";
    private static final String getChatsByUsers = "select * from chats where user_id_1 = GREATEST(?::UUID, ?::UUID) and user_id_2 = LEAST(?::UUID, ?::UUID)";
    private static final String getAllChatsFromUser = "select * from chats where user_id_1 = (?::UUID) or user_id_2 = (?::UUID)";
    private static final String getAllMessagesFromChat = "select * from messages where chat_id = (?::UUID) order by created_at desc";
    private static final String getChatById = "select * from chats where chat_id = (?::UUID)";

    static void insertChat(UUID user_id_1, UUID user_id_2) {
        try (
                Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(insertChat)) {
            int i = 1;
            pstmt.setObject(i++, user_id_1);
            pstmt.setObject(i++, user_id_2);
            pstmt.setObject(i++, user_id_1);
            pstmt.setObject(i++, user_id_2);
            pstmt.executeUpdate();
        } catch (SQLException e) {
            log.error("Error inserting chat: {}", e.getMessage());
        }
    }

    static Optional<OffsetDateTime> insertMessageToChat(UUID sender_id, UUID reciever_id, String message,
            UUID chat_id) {
        try (
                Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(insertMessage);) {
            int i = 1;
            pstmt.setObject(i++, sender_id);
            pstmt.setObject(i++, reciever_id);
            pstmt.setObject(i++, message);
            pstmt.setObject(i++, chat_id);
            ResultSet results = pstmt.executeQuery();
            return Optional.of(results.getObject("created_at", OffsetDateTime.class));
        } catch (SQLException e) {
            log.error("Error inserting message: {}", e.getMessage());
            return Optional.empty();
        }
    }

    static Optional<SimpleChat> getChatByUsers(UUID user_id_1, UUID user_id_2) {
        SimpleChat chat = null;
        try (
                Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(getChatsByUsers)) {
            int i = 1;
            pstmt.setObject(i++, user_id_1);
            pstmt.setObject(i++, user_id_2);
            pstmt.setObject(i++, user_id_1);
            pstmt.setObject(i++, user_id_2);
            ResultSet results = pstmt.executeQuery();
            results.next();
            chat = Util.toSimpleChat(results);
            return Optional.of(chat);
        } catch (SQLException e) {
            log.error("Error retrieving chats by user ids: {}", e.getMessage());
            return Optional.empty();
        }
    }

    static Optional<SimpleChat> getChatById(UUID chat_id) {
        SimpleChat chat = null;
        try (
                Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(getChatById);) {
            int i = 1;
            pstmt.setObject(i++, chat_id);
            ResultSet results = pstmt.executeQuery();
            results.next();
            chat = Util.toSimpleChat(results);
            return Optional.of(chat);
        } catch (SQLException e) {
            log.error("Error retrieving chats by chat id: {}", e.getMessage());
            return Optional.empty();
        }
    }

    static Optional<ArrayList<SimpleChat>> getAllChatsFromUser(UUID user_id) {
        ArrayList<SimpleChat> ret = new ArrayList<>();
        try (
                Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(getAllChatsFromUser);) {
            int i = 1;
            pstmt.setObject(i++, user_id);
            pstmt.setObject(i++, user_id);
            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                ret.add(Util.toSimpleChat(results));
            }
            return Optional.of(ret);
        } catch (SQLException e) {
            log.error("Error retrieving chats by user ids: {}", e.getMessage());
            return Optional.empty();
        }
    }

    static Optional<List<MessageDTO>> getMessagesFromChat(UUID chat_id) {
        ArrayList<MessageDTO> ret = new ArrayList<>();
        try (
                Connection conn = getConnection();
                PreparedStatement pstmt = conn.prepareStatement(getAllMessagesFromChat);) {
            int i = 1;
            pstmt.setObject(i++, chat_id);
            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                ret.add(Util.toMessageDTO(results));
            }
            return Optional.of(ret);
        } catch (SQLException e) {
            log.error("Error retrieving messages by user chat id: {}", e.getMessage());
        }
        return Optional.empty();
    }
}
