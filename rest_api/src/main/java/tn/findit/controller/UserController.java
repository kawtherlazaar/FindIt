package tn.findit.controller;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import tn.findit.model.AppUser;
import tn.findit.repository.UserRepository;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    private AppUser getCurrentUser() {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof String email && !email.equals("anonymousUser")) {
            return userRepository.findByEmail(email).orElse(null);
        }
        return null;
    }

    @GetMapping("/me")
    public ResponseEntity<?> getMyProfile() {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }
        return ResponseEntity.ok(mapToPrivateDTO(current));
    }

    @PutMapping("/me")
    public ResponseEntity<?> updateMyProfile(@RequestBody Map<String, String> body) {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        if (body.containsKey("fullName") && body.get("fullName") != null) {
            current.setFullName(body.get("fullName").trim());
        }

        if (body.containsKey("username") && body.get("username") != null) {
            String newUsername = body.get("username").replaceAll("^@", "").trim();
            if (!newUsername.equalsIgnoreCase(current.getUsername())) {
                if (userRepository.existsByUsername(newUsername)) {
                    return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("message", "Le username '@" + newUsername + "' est déjà pris."));
                }
                current.setUsername(newUsername);
            }
        }

        if (body.containsKey("phone")) {
            current.setPhone(body.get("phone"));
        }

        if (body.containsKey("avatarUrl")) {
            current.setAvatarUrl(body.get("avatarUrl"));
        }

        userRepository.save(current);
        return ResponseEntity.ok(mapToPrivateDTO(current));
    }

    @PostMapping(value = "/me/avatar", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> uploadAvatar(@RequestPart("file") MultipartFile file) throws IOException {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        if (file.isEmpty() || file.getSize() > 5 * 1024 * 1024) {
            return ResponseEntity.badRequest().body(Map.of("message", "Photo vide ou supérieure à 5 MB."));
        }

        if (!isValidImageFile(file)) {
            return ResponseEntity.badRequest().body(Map.of("message", "Formats acceptés : JPG, PNG, WEBP."));
        }

        Path dir = Paths.get("uploads");
        Files.createDirectories(dir);
        String originalName = file.getOriginalFilename() != null ? Paths.get(file.getOriginalFilename()).getFileName().toString() : "avatar.jpg";
        String fileName = "avatar_" + UUID.randomUUID() + "_" + originalName;
        Files.copy(file.getInputStream(), dir.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);

        current.setAvatarUrl(fileName);
        userRepository.save(current);

        Map<String, Object> response = new HashMap<>(mapToPrivateDTO(current));
        response.put("message", "Photo de profil mise à jour avec succès.");
        return ResponseEntity.ok(response);
    }

    @DeleteMapping("/me/avatar")
    public ResponseEntity<?> deleteAvatar() {
        AppUser current = getCurrentUser();
        if (current == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Non authentifié"));
        }

        current.setAvatarUrl(null);
        userRepository.save(current);

        Map<String, Object> response = new HashMap<>(mapToPrivateDTO(current));
        response.put("message", "Photo de profil supprimée.");
        return ResponseEntity.ok(response);
    }

    @GetMapping("/check-username")
    public ResponseEntity<?> checkUsername(@RequestParam String username) {
        String clean = username.replaceAll("^@", "").trim();
        AppUser current = getCurrentUser();
        boolean isMine = current != null && clean.equalsIgnoreCase(current.getUsername());
        boolean available = isMine || !userRepository.existsByUsername(clean);
        return ResponseEntity.ok(Map.of("username", clean, "available", available));
    }

    @GetMapping("/search")
    public ResponseEntity<?> searchUsers(@RequestParam(required = false, defaultValue = "") String q) {
        AppUser current = getCurrentUser();
        List<AppUser> users = userRepository.searchUsers(q);
        List<Map<String, Object>> publicUsers = users.stream()
            .filter(u -> current == null || !u.getId().equals(current.getId()))
            .map(this::mapToPublicDTO)
            .collect(Collectors.toList());

        return ResponseEntity.ok(publicUsers);
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getPublicProfile(@PathVariable Long id) {
        AppUser user = userRepository.findById(id).orElse(null);
        if (user == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Utilisateur non trouvé"));
        }
        return ResponseEntity.ok(mapToPublicDTO(user));
    }

    private boolean isValidImageFile(MultipartFile file) {
        if (file == null || file.isEmpty()) return false;
        String contentType = file.getContentType();
        if (contentType != null) {
            String lowerType = contentType.toLowerCase();
            if (lowerType.startsWith("image/jpeg") || lowerType.startsWith("image/jpg") ||
                lowerType.startsWith("image/png") || lowerType.startsWith("image/webp") ||
                lowerType.startsWith("image/gif")) {
                return true;
            }
        }
        String originalFilename = file.getOriginalFilename();
        if (originalFilename != null) {
            String lowerName = originalFilename.toLowerCase();
            if (lowerName.endsWith(".jpg") || lowerName.endsWith(".jpeg") ||
                lowerName.endsWith(".png") || lowerName.endsWith(".webp") ||
                lowerName.endsWith(".gif")) {
                return true;
            }
        }
        return false;
    }

    private Map<String, Object> mapToPrivateDTO(AppUser user) {
        Map<String, Object> dto = mapToPublicDTO(user);
        dto.put("email", user.getEmail());
        dto.put("phone", user.getPhone());
        return dto;
    }

    private Map<String, Object> mapToPublicDTO(AppUser user) {
        Map<String, Object> dto = new HashMap<>();
        dto.put("id", user.getId());
        dto.put("fullName", user.getFullName());
        dto.put("username", user.getUsername() != null ? user.getUsername() : "user_" + user.getId());
        dto.put("avatarUrl", user.getAvatarUrl());
        dto.put("createdAt", user.getCreatedAt() != null ? user.getCreatedAt().toString().split("T")[0] : null);
        return dto;
    }
}
