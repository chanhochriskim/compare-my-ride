package com.boilertickets.chat;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import com.boilertickets.chats.api.ChatIdApi;
import com.boilertickets.chats.api.DefaultApi;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.boilertickets.Util;
import com.boilertickets.chats.api.model.MessageDTO;
import com.boilertickets.chats.api.model.SimpleChat;
import com.boilertickets.model.User;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/chats")
public class ChatController implements ChatIdApi, DefaultApi {
    Logger l = LoggerFactory.getLogger(this.getClass());

    /**
     * Get messages from a chat
     * get /chats/{chat-id}/messages
     */
    @Override
    public ResponseEntity<List<MessageDTO>> chatIdMessagesGet(UUID chatId) {
        l.info("In chatIdMessagesGet");
        Optional<List<MessageDTO>> opMessages = ChatDBPostgres.getMessagesFromChat(chatId);
        return opMessages.map(ResponseEntity::ok)
                         .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND).build());
    }

    /**
     * Insert a message into a chat
     * post /chats/{chat-id}/messages
     */
    @Override
    public ResponseEntity<OffsetDateTime> chatIdMessagesPost(UUID chatId, @Valid MessageDTO messageDTO) {
        l.info("In chatIdMessagesPost");
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        Optional<SimpleChat> targetChat = ChatDBPostgres.getChatById(chatId);
        // We must reject the request if:
        // 1. Chat does not exist
        // 2. Sender id does not match with user id issuing request
        // 3. User id issuing request is not in the specified chat
        if (targetChat.isEmpty() || !targetChat.get().getChatId().equals(chatId)) {
            l.error("Requested chat does not exist or does not match : {} vs {}",
                    chatId,
                    targetChat.map(SimpleChat::getChatId)
                              .map(UUID::toString)
                              .orElse("empty"));
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
        if (!messageDTO.getSenderId().equals(opUser.get().getUserId())) {
            l.error("Sender id does not match with issuer id {} vs {}",
                    messageDTO.getSenderId(),
                    opUser.get().getUserId());
            return ResponseEntity.status(HttpStatus.NOT_ACCEPTABLE).build();
        }
        if (!targetChat.get().getMemberId1().equals(opUser.get().getUserId())
            && !targetChat.get().getMemberId2().equals(opUser.get().getUserId())) {
            l.error("Issuer not member of specified chat: {} not in {} {}",
                    opUser.get().getUserId(),
                    targetChat.get().getMemberId1(),
                    targetChat.get().getMemberId2());
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }


        return ChatDBPostgres.insertMessageToChat(messageDTO.getSenderId(),
                                                  messageDTO.getRecieverId(),
                                                  messageDTO.getMessage(),
                                                  messageDTO.getChatId())
                             .map(ResponseEntity::ok)
                             .orElse(ResponseEntity.status(HttpStatus.BAD_REQUEST).build());

    }

    /**
     * Get list of chats
     * get /chats
     */
    @Override
    public ResponseEntity<List<SimpleChat>> rootGet() {
        l.info("In GET /chats/");
        Optional<User> opUser = Util.getCurrentUser();
        if (opUser.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }

        Optional<ArrayList<SimpleChat>> chats = ChatDBPostgres.getAllChatsFromUser(opUser.get().getUserId());
        Optional<ResponseEntity<List<SimpleChat>>> opRet = chats.map(ResponseEntity::ok);
        return opRet.orElse(ResponseEntity.status(HttpStatus.NOT_FOUND).build());
    }

    /**
     * Create a chat
     * post /chats
     */
    @Override
    public ResponseEntity<SimpleChat> rootPost(@Valid SimpleChat simpleChat) {
        l.info("In POST /chats/");
        ChatDBPostgres.insertChat(simpleChat.getMemberId1(), simpleChat.getMemberId2());
        Optional<SimpleChat> createdChat = ChatDBPostgres.getChatByUsers(simpleChat.getMemberId1(),
                                                                         simpleChat.getMemberId2());
        return createdChat.map(ResponseEntity::ok).orElseGet(() -> ResponseEntity.badRequest().build());
    }
}