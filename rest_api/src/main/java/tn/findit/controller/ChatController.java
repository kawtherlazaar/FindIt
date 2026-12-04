package tn.findit.controller;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import tn.findit.model.AppUser;
import tn.findit.model.Conversation;
import tn.findit.model.Item;
import tn.findit.model.Message;
import tn.findit.repository.ConversationRepository;
import tn.findit.repository.ItemRepository;
import tn.findit.repository.MessageRepository;
import tn.findit.repository.UserRepository;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final ConversationRepository conversationRepository;
    private final MessageRepository messageRepository;
    private final UserRepository userRepository;
    private final ItemRepository itemRepository;

    public ChatController(ConversationRepository conversationRepository,
                          MessageRepository messageRepository,
                          UserRepository userRepository,
                          ItemRepository itemRepository) {
        this.conversationRepository = conversationRepository;
        this.messageRepository = messageRepository;
        this.userRepository = userRepository;
        this.itemRepository = itemRepository;
    }

    private AppUser getCurrentUser() {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof String email && !email.equals("anonymousUser")) {
            return userRepository.findByEmail(email).orElse(null);
        }
        return null;
    }

    public record StartConversationRequest(
        Long targetUserId,
        Long itemId,
        String initialMessage
    ) {}

    public record SendMessageRequest(
        String content
    ) {}

    @GetMapping("/unread-count")
    public ResponseEntity<?> getUnreadCount() {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        long unreadCount = messageRepository.countTotalUnreadForUser(current.getId());
        return ResponseEntity.ok(Map.of("unreadCount", unreadCount));
    }

    @GetMapping("/conversations")
    public ResponseEntity<?> getMyConversations() {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        List<Conversation> conversations = conversationRepository.findByUserId(current.getId());
        List<Map<String, Object>> dtos = conversations.stream()
            .map(c -> mapToConversationDTO(c, current.getId()))
            .collect(Collectors.toList());

        return ResponseEntity.ok(dtos);
    }

    @PostMapping("/conversations")
    @Transactional
    public ResponseEntity<?> startConversation(@RequestBody StartConversationRequest r) {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        if (r.targetUserId() == null || r.targetUserId().equals(current.getId())) {
            return ResponseEntity.badRequest().body(Map.of("message", "Destinataire invalide"));
        }

        AppUser target = userRepository.findById(r.targetUserId()).orElse(null);
        if (target == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Destinataire introuvable"));
        }

        Item item = r.itemId() != null ? itemRepository.findById(r.itemId()).orElse(null) : null;

        List<Conversation> existing = conversationRepository.findBetweenUsersAndItem(current.getId(), target.getId(), r.itemId());
        Conversation conversation;
        if (!existing.isEmpty()) {
            conversation = existing.get(0);
            if (item != null && conversation.getItem() == null) {
                conversation.setItem(item);
                conversation = conversationRepository.save(conversation);
            }
        } else {
            List<Conversation> anyExisting = conversationRepository.findBetweenUsersAndItem(current.getId(), target.getId(), null);
            if (!anyExisting.isEmpty()) {
                conversation = anyExisting.get(0);
                if (item != null && conversation.getItem() == null) {
                    conversation.setItem(item);
                    conversation = conversationRepository.save(conversation);
                }
            } else {
                conversation = new Conversation();
                conversation.setUser1(current);
                conversation.setUser2(target);
                conversation.setItem(item);
                conversation.setLastMessageAt(LocalDateTime.now());
                conversation = conversationRepository.save(conversation);
            }
        }

        if (r.initialMessage() != null && !r.initialMessage().trim().isEmpty()) {
            Message msg = new Message();
            msg.setConversation(conversation);
            msg.setSender(current);
            msg.setContent(r.initialMessage().trim());
            msg.setCreatedAt(LocalDateTime.now());
            messageRepository.save(msg);

            conversation.setLastMessage(r.initialMessage().trim());
            conversation.setLastMessageAt(LocalDateTime.now());
            conversationRepository.save(conversation);
        }

        return ResponseEntity.status(HttpStatus.CREATED).body(mapToConversationDTO(conversation, current.getId()));
    }

    @GetMapping("/conversations/{id}/messages")
    @Transactional
    public ResponseEntity<?> getMessages(@PathVariable Long id) {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        Conversation conversation = conversationRepository.findById(id).orElse(null);
        if (conversation == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Conversation introuvable"));
        }

        // Sécurité : Seuls les participants peuvent accéder aux messages
        if (!conversation.getUser1().getId().equals(current.getId()) &&
            !conversation.getUser2().getId().equals(current.getId())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Accès refusé à cette conversation"));
        }

        // Marquer les messages comme lus
        messageRepository.markAsRead(id, current.getId());

        List<Message> messages = messageRepository.findByConversationIdOrderByCreatedAtAsc(id);
        List<Map<String, Object>> dtos = messages.stream()
            .map(m -> mapToMessageDTO(m, current.getId()))
            .collect(Collectors.toList());

        return ResponseEntity.ok(dtos);
    }

    @PostMapping("/conversations/{id}/messages")
    @Transactional
    public ResponseEntity<?> sendMessage(@PathVariable Long id, @RequestBody SendMessageRequest r) {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        if (r.content() == null || r.content().trim().isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("message", "Le message ne peut pas être vide"));
        }

        Conversation conversation = conversationRepository.findById(id).orElse(null);
        if (conversation == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Conversation introuvable"));
        }

        // Sécurité : Seuls les participants peuvent envoyer un message
        if (!conversation.getUser1().getId().equals(current.getId()) &&
            !conversation.getUser2().getId().equals(current.getId())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Accès refusé"));
        }

        Message msg = new Message();
        msg.setConversation(conversation);
        msg.setSender(current);
        msg.setContent(r.content().trim());
        msg.setCreatedAt(LocalDateTime.now());
        Message saved = messageRepository.save(msg);

        conversation.setLastMessage(r.content().trim());
        conversation.setLastMessageAt(LocalDateTime.now());
        conversationRepository.save(conversation);

        return ResponseEntity.status(HttpStatus.CREATED).body(mapToMessageDTO(saved, current.getId()));
    }

    @PutMapping("/conversations/{id}/read")
    @Transactional
    public ResponseEntity<?> markAsRead(@PathVariable Long id) {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        messageRepository.markAsRead(id, current.getId());
        return ResponseEntity.ok(Map.of("message", "Messages marqués comme lus"));
    }

    private Map<String, Object> mapToConversationDTO(Conversation c, Long currentUserId) {
        AppUser other = c.getUser1().getId().equals(currentUserId) ? c.getUser2() : c.getUser1();

        Map<String, Object> otherUserMap = new HashMap<>();
        otherUserMap.put("id", other.getId());
        otherUserMap.put("fullName", other.getFullName());
        otherUserMap.put("username", other.getUsername() != null ? other.getUsername() : "user_" + other.getId());
        otherUserMap.put("avatarUrl", other.getAvatarUrl());

        Map<String, Object> dto = new HashMap<>();
        dto.put("id", c.getId());
        dto.put("otherUser", otherUserMap);
        if (c.getItem() != null) {
            Map<String, Object> itemMap = new HashMap<>();
            itemMap.put("id", c.getItem().getId());
            itemMap.put("title", c.getItem().getTitle());
            itemMap.put("type", c.getItem().getType());
            dto.put("item", itemMap);
        }
        dto.put("lastMessage", c.getLastMessage());
        dto.put("lastMessageAt", c.getLastMessageAt() != null ? c.getLastMessageAt().toString() : null);

        long unreadCount = messageRepository.countByConversationIdAndSenderIdNotAndIsReadFalse(c.getId(), currentUserId);
        dto.put("unreadCount", unreadCount);

        return dto;
    }

    private Map<String, Object> mapToMessageDTO(Message m, Long currentUserId) {
        Map<String, Object> dto = new HashMap<>();
        dto.put("id", m.getId());
        dto.put("conversationId", m.getConversation().getId());
        dto.put("senderId", m.getSender().getId());
        dto.put("senderName", m.getSender().getFullName());
        dto.put("senderAvatar", m.getSender().getAvatarUrl());
        dto.put("content", m.getContent());
        dto.put("isRead", m.isRead());
        dto.put("createdAt", m.getCreatedAt() != null ? m.getCreatedAt().toString() : null);
        dto.put("isMe", m.getSender().getId().equals(currentUserId));
        return dto;
    }
}
