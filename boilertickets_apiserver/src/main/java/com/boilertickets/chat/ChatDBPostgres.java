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

    private static final String insertChat = "insert into chats (user_id_1, user_id_2) values (GREATEST(?, ?), LEAST(?, ?)) returning user_id_1, user_id_2, chat_id";
    private static final String insertChatsEmpty = "insert into chats (user_id_1, user_id_2) values";
    private static final String insertChatsValue = " (GREATEST(?, ?), LEAST(?, ?))";
    private static final String insertChatsConnector = ",";
    private static final String insertChatsTerminator = " on conflict do nothing returning user_id_1, user_id_2, chat_id"; // on conflict ("chat_bidirectional") do nothing

    private static final String insertMessage = "insert into messages (sender_id, reciever_id, message, chat_id) values (?, ?, ?, ?) returning created_at";
    private static final String insertMultipleMessagesPreamble = "insert into  messages (sender_id, reciever_id, message, chat_id) values";
    private static final String insertMultipleMessagesValue = " (?, ?, ?, ?)";
    private static final String insertMultipleMessagesConnector = ",";
    private static final String insertMultipleMessagesTerminator = " returning created_at";

    private static final String getChatsByUsers = "select * from chats where user_id_1 = GREATEST(?, ?) and user_id_2 = LEAST(?, ?)";
    private static final String getAllChatsFromUser = "select * from chats where user_id_1 = (?) or user_id_2 = (?)";
    private static final String getAllMessagesFromChat = "select * from messages where chat_id = (?) order by created_at asc";
    private static final String getChatById = "select * from chats where chat_id = (?)";

    public static Optional<SimpleChat> insertChat(UUID user_id_1, UUID user_id_2) {
        try (
            Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(insertChat)) {
            int i = 1;
            pstmt.setObject(i++, user_id_1);
            pstmt.setObject(i++, user_id_2);
            pstmt.setObject(i++, user_id_1);
            pstmt.setObject(i++, user_id_2);
            ResultSet resultSet = pstmt.executeQuery();
            if (resultSet.next()) {
                return Optional.of(new SimpleChat((UUID) resultSet.getObject("user_id_1"), (UUID) resultSet.getObject("user_id_2"))
                                       .chatId((UUID) resultSet.getObject("chat_Id")));
            } else {
                throw new SQLException("insertion failed");
            }
        } catch (SQLException e) {
            log.error("Error inserting chat: {}", e.getMessage());
        }
        return Optional.empty();
    }

    public static Optional<List<SimpleChat>> insertChats(UUID sender, List<UUID> receivers) {
        String statement = insertChatsEmpty;
        if (receivers.size() == 0)
            return Optional.of(new ArrayList<>());
        for (int i = 0; i < receivers.size() - 1; i++) {
            statement += insertChatsValue + insertChatsConnector;
        }
        statement += insertChatsValue + insertChatsTerminator;
        List<SimpleChat> ret = new ArrayList<>();
        try (
            Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(statement)) {
            int j = 1;
            for (UUID receiver : receivers) {
                pstmt.setObject(j++, sender);
                pstmt.setObject(j++, receiver);
                pstmt.setObject(j++, sender);
                pstmt.setObject(j++, receiver);
            }
            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                ret.add(new SimpleChat((UUID) results.getObject("user_id_1"), (UUID) results.getObject("user_id_2"))
                            .chatId((UUID) results.getObject("chat_Id")));
            }

        } catch (SQLException e) {
            log.error("Error inserting multiple chats: {}", e.getMessage());
            return Optional.empty();
        }
        return Optional.of(ret);
    }

    public static Optional<List<OffsetDateTime>> insertMessageToMultipleChats(UUID sender_id, List<SimpleChat> chats,
                                                                              String message) {
        String statement = insertMultipleMessagesPreamble;
        if (chats.size() == 0)
            return Optional.of(new ArrayList<>());
        for (int i = 0; i < chats.size() - 1; i++) {
            statement += insertMultipleMessagesValue + insertMultipleMessagesConnector;
        }
        statement += insertMultipleMessagesValue + insertMultipleMessagesTerminator;
        List<OffsetDateTime> ret = new ArrayList<>();
        try (
            Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(statement)) {
            int i = 1;
            for (SimpleChat chat : chats) {
                pstmt.setObject(i++, sender_id);
                pstmt.setObject(i++, sender_id == chat.getMemberId1() ? chat.getMemberId1() : chat.getMemberId2());
                pstmt.setString(i++, message);
                pstmt.setObject(i++, chat.getChatId());
            }
            ResultSet results = pstmt.executeQuery();
            while (results.next()) {
                ret.add(results.getObject("created_at", OffsetDateTime.class));
            }
        } catch (SQLException e) {
            log.error("Error inserting multiple messages: ", e.getMessage());
            return Optional.empty();
        }

        return Optional.of(ret);
    }

    public static Optional<OffsetDateTime> insertMessageToChat(UUID sender_id, UUID reciever_id, String message,
                                                               UUID chat_id) {
        try (
            Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(insertMessage);) {
            int i = 1;
            pstmt.setObject(i++, sender_id);
            pstmt.setObject(i++, reciever_id);
            pstmt.setString(i++, message);
            pstmt.setObject(i++, chat_id);
            ResultSet results = pstmt.executeQuery();
            if (!results.next()) {
                throw new SQLException(String.format("no matching entry for sender %s receiver %s in chat %s",
                                                     sender_id.toString(),
                                                     reciever_id.toString(),
                                                     chat_id.toString()));
            }
            OffsetDateTime timestamp = results.getObject("created_at", OffsetDateTime.class);
            return Optional.of(timestamp);
        } catch (SQLException e) {
            log.error("Error inserting message: {}", e.getMessage());
            return Optional.empty();
        }
    }

    public static Optional<SimpleChat> getChatByUsers(UUID user_id_1, UUID user_id_2) {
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

    public static Optional<SimpleChat> getChatById(UUID chat_id) {
        try (
            Connection conn = getConnection();
            PreparedStatement pstmt = conn.prepareStatement(getChatById);) {
            int i = 1;
            pstmt.setObject(i++, chat_id);
            ResultSet results = pstmt.executeQuery();

            if (results.next()) {
                SimpleChat chat = new SimpleChat(
                    (UUID) results.getObject("user_id_1"),
                    (UUID) results.getObject("user_id_2"))
                    .chatId((UUID) results.getObject("chat_id"));
                return Optional.of(chat);

            } else {
                throw new SQLException(String.format("No chat matches chatid %s", chat_id));
            }

        } catch (SQLException e) {
            log.error("Error retrieving chats by chat id: {}", e.getMessage());
            return Optional.empty();
        }
    }

    public static Optional<ArrayList<SimpleChat>> getAllChatsFromUser(UUID user_id) {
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

    public static Optional<List<MessageDTO>> getMessagesFromChat(UUID chat_id) {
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
