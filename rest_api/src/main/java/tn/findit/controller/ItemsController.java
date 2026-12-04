package tn.findit.controller;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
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

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import tn.findit.model.AppUser;
import tn.findit.model.Category;
import tn.findit.model.Item;
import tn.findit.repository.CategoryRepository;
import tn.findit.repository.ItemRepository;
import tn.findit.repository.UserRepository;

@RestController
@RequestMapping("/api/items")
public class ItemsController {

    private final ItemRepository itemRepository;
    private final CategoryRepository categoryRepository;
    private final UserRepository userRepository;

    public ItemsController(ItemRepository itemRepository,
                           CategoryRepository categoryRepository,
                           UserRepository userRepository) {
        this.itemRepository = itemRepository;
        this.categoryRepository = categoryRepository;
        this.userRepository = userRepository;
    }

    public record ItemRequest(
        @NotBlank String type,
        @NotBlank String title,
        @NotBlank String description,
        @NotNull Long categoryId,
        @NotNull LocalDate dateOccurred,
        @NotBlank String area
    ) {}

    @GetMapping
    public Map<String, Object> search(
        @RequestParam(required = false) String keyword,
        @RequestParam(required = false) String type,
        @RequestParam(required = false) Long categoryId,
        @RequestParam(required = false) String area
    ) {
        List<Item> items = itemRepository.searchItems(keyword, type, categoryId, area);
        List<Map<String, Object>> formattedItems = items.stream()
            .map(this::mapToDTO)
            .collect(Collectors.toList());

        return Map.of("items", formattedItems);
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getById(@PathVariable Long id) {
        return itemRepository.findById(id)
            .map(item -> ResponseEntity.ok(mapToDTO(item)))
            .orElseGet(() -> ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Annonce non trouvée")));
    }

    @PostMapping
    public ResponseEntity<?> create(@Valid @RequestBody ItemRequest r) {
        if (!List.of("LOST", "FOUND").contains(r.type().toUpperCase())) {
            return ResponseEntity.badRequest().body(Map.of("message", "Le type doit être LOST ou FOUND"));
        }

        // Récupération de l'utilisateur connecté via JWT
        String email = null;
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof String p && !p.equals("anonymousUser")) {
            email = p;
        }

        AppUser user = null;
        if (email != null) {
            user = userRepository.findByEmail(email).orElse(null);
        }

        // Si aucun utilisateur authentifié n'est trouvé, utiliser un utilisateur par défaut
        if (user == null) {
            user = userRepository.findAll().stream().findFirst().orElseGet(() -> {
                AppUser defaultUser = new AppUser();
                defaultUser.setFullName("Utilisateur FindIt");
                defaultUser.setEmail("user@findit.tn");
                defaultUser.setPasswordHash("$2a$10$defaultHash");
                return userRepository.save(defaultUser);
            });
        }

        // Récupération de la catégorie
        Category category = categoryRepository.findById(r.categoryId()).orElseGet(() -> {
            return categoryRepository.findAll().stream().findFirst().orElseGet(() -> {
                Category cat = new Category();
                cat.setName("Autre");
                cat.setDescription("Catégorie par défaut");
                return categoryRepository.save(cat);
            });
        });

        Item item = new Item();
        item.setUser(user);
        item.setCategory(category);
        item.setType(r.type().toUpperCase());
        item.setTitle(r.title());
        item.setDescription(r.description());
        item.setDateOccurred(r.dateOccurred());
        item.setArea(r.area());
        item.setStatus("ACTIVE");

        Item saved = itemRepository.save(item);

        return ResponseEntity.status(HttpStatus.CREATED).body(mapToDTO(saved));
    }

    @PostMapping(value = "/{id}/photo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> photo(@PathVariable Long id, @RequestPart("file") MultipartFile file) throws IOException {
        Item item = itemRepository.findById(id).orElse(null);
        if (item == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Annonce non trouvée"));
        }

        if (file.isEmpty() || file.getSize() > 5 * 1024 * 1024) {
            return ResponseEntity.badRequest().body(Map.of("message", "Photo vide ou supérieure à 5 MB."));
        }

        if (!isValidImageFile(file)) {
            return ResponseEntity.badRequest().body(Map.of("message", "Formats acceptés : JPG, PNG, WEBP."));
        }

        Path dir = Paths.get("uploads");
        Files.createDirectories(dir);
        String fileName = UUID.randomUUID() + "_" + Paths.get(file.getOriginalFilename()).getFileName();
        Files.copy(file.getInputStream(), dir.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);

        item.setPhotoPath(fileName);
        itemRepository.save(item);

        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
            "storedAs", fileName,
            "imageUrl", fileName,
            "message", "Photo enregistrée avec succès."
        ));
    }

    @PutMapping("/{id}/close")
    public ResponseEntity<?> closeItem(@PathVariable Long id) {
        Item item = itemRepository.findById(id).orElse(null);
        if (item == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Annonce non trouvée"));
        }
        item.setStatus("CLOSED");
        itemRepository.save(item);
        return ResponseEntity.ok(mapToDTO(item));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteItem(@PathVariable Long id) {
        if (!itemRepository.existsById(id)) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Annonce non trouvée"));
        }
        itemRepository.deleteById(id);
        return ResponseEntity.ok(Map.of("message", "Annonce supprimée avec succès"));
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

    private Map<String, Object> mapToDTO(Item item) {
        Map<String, Object> dto = new HashMap<>();
        dto.put("id", item.getId());
        dto.put("type", item.getType());
        dto.put("title", item.getTitle());
        dto.put("description", item.getDescription());
        dto.put("categoryId", item.getCategory() != null ? item.getCategory().getId() : null);
        dto.put("categoryName", item.getCategory() != null ? item.getCategory().getName() : "Autre");
        dto.put("dateOccurred", item.getDateOccurred() != null ? item.getDateOccurred().toString() : null);
        dto.put("area", item.getArea());
        dto.put("imageUrl", item.getPhotoPath());
        dto.put("status", item.getStatus());
        dto.put("userId", item.getUser() != null ? item.getUser().getId() : null);
        dto.put("userEmail", item.getUser() != null ? item.getUser().getEmail() : null);
        dto.put("userFullName", item.getUser() != null ? item.getUser().getFullName() : null);
        dto.put("username", item.getUser() != null ? item.getUser().getUsername() : null);
        dto.put("userAvatarUrl", item.getUser() != null ? item.getUser().getAvatarUrl() : null);
        return dto;
    }
}
