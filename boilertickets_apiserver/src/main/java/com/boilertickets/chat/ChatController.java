package com.boilertickets.chat;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.boilertickets.Util;
import com.boilertickets.chats.api.ChatsApi;
import com.boilertickets.chats.api.model.MessageDTO;
import com.boilertickets.chats.api.model.SimpleChat;
import com.boilertickets.model.User;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/chats")
public class ChatController implements ChatsApi {

    /**
     * Get messages from a chat
     * get /chats/{chat-id}/messages
     */
    @Override
    public ResponseEntity<List<MessageDTO>> chatsChatIdMessagesGet(UUID chatId) {

        Optional<List<MessageDTO>> opMessages = ChatDBPostgres.getMessagesFromChat(chatId);
        return opMessages.map(e -> ResponseEntity.ok(e))
                .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND).build());
    }

    /**
     * Insert a message into a chat
     * post /chats/{chat-id}/messages
     */
    @Override
    public ResponseEntity<OffsetDateTime> chatsChatIdMessagesPost(UUID chatId, @Valid MessageDTO messageDTO) {
        Optional<User> opUser = Util.getCurrentUser();
        if (!opUser.isPresent()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        Optional<SimpleChat> targetChat = ChatDBPostgres.getChatById(chatId);
        // We must reject the request if:
        // 1. Chat does not exist
        // 2. Sender id does not match with user id issuing request
        // 3. User id issuing request is not in the specified chat
        if (targetChat.isEmpty() || targetChat.get().getChatId() != chatId ||
                messageDTO.getSenderId() != opUser.get().getUserId()
                || (targetChat.get().getMemberId1() != opUser.get().getUserId()
                        && targetChat.get().getMemberId2() != opUser.get().getUserId())) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).build();
        }
        Optional<OffsetDateTime> createdAt = ChatDBPostgres.insertMessageToChat(messageDTO.getSenderId(),
                messageDTO.getRecieverId(),
                messageDTO.getMessage(), messageDTO.getChatId());
        return createdAt.map(e -> ResponseEntity.ok(e))
                .orElse(ResponseEntity.status(HttpStatus.BAD_REQUEST).build());

    }

    /**
     * Get list of chats
     * get /chats
     */
    @Override
    public ResponseEntity<List<SimpleChat>> chatsGet() {
        Optional<User> opUser = Util.getCurrentUser();
        if (!opUser.isPresent()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }

        Optional<ArrayList<SimpleChat>> chats = ChatDBPostgres.getAllChatsFromUser(opUser.get().getUserId());
        Optional<ResponseEntity<List<SimpleChat>>> opRet = chats.map(e -> ResponseEntity.ok(e));
        return opRet.orElse(ResponseEntity.status(HttpStatus.NOT_FOUND).build());
    }

    /**
     * Create a chat
     * post /chats
     */
    @Override
    public ResponseEntity<SimpleChat> chatsPost(@Valid SimpleChat simpleChat) {
        ChatDBPostgres.insertChat(simpleChat.getMemberId1(), simpleChat.getMemberId2());
        Optional<SimpleChat> createdChat = ChatDBPostgres.getChatByUsers(simpleChat.getMemberId1(),
                simpleChat.getMemberId2());
        if (createdChat.isPresent()) {
            return ResponseEntity.ok(createdChat.get());
        } else {
            return ResponseEntity.badRequest().build();
        }
    }
}