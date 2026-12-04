package tn.findit.controller;

import java.util.HashMap;
import java.util.Map;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;

import tn.findit.model.AppUser;
import tn.findit.repository.UserRepository;
import tn.findit.security.JwtService;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final UserRepository users;
    private final JwtService jwt;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public AuthController(UserRepository users, JwtService jwt) {
        this.users = users;
        this.jwt = jwt;
    }

    public record RegisterRequest(
        @NotBlank String fullName,
        String username,
        @Email @NotBlank String email,
        @Size(min = 6) String password,
        @NotBlank String confirmPassword
    ) {}

    public record LoginRequest(
        @Email @NotBlank String email,
        @NotBlank String password
    ) {}

    @PostMapping("/register")
    public ResponseEntity<?> register(@Valid @RequestBody RegisterRequest r) {
        if (!r.password().equals(r.confirmPassword())) {
            return ResponseEntity.badRequest().body(Map.of("message", "Les mots de passe ne correspondent pas."));
        }
        if (users.existsByEmail(r.email())) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("message", "Adresse email déjà utilisée."));
        }

        String finalUsername;
        if (r.username() != null && !r.username().trim().isEmpty()) {
            finalUsername = r.username().replaceAll("^@", "").trim();
            if (users.existsByUsername(finalUsername)) {
                return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("message", "Le username '@" + finalUsername + "' est déjà utilisé par un autre membre."));
            }
        } else {
            String baseUsername = r.email().split("@")[0].replaceAll("[^a-zA-Z0-9_]", "_");
            finalUsername = baseUsername;
            int count = 1;
            while (users.existsByUsername(finalUsername)) {
                finalUsername = baseUsername + count;
                count++;
            }
        }

        AppUser u = new AppUser();
        u.setFullName(r.fullName());
        u.setUsername(finalUsername);
        u.setEmail(r.email().toLowerCase());
        u.setPasswordHash(encoder.encode(r.password()));
        users.save(u);

        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
            "message", "Compte créé avec succès.",
            "username", finalUsername
        ));
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginRequest r) {
        AppUser u = users.findByEmail(r.email().toLowerCase()).orElse(null);
        if (u == null || !encoder.matches(r.password(), u.getPasswordHash())) {
            return ResponseEntity.status(401).body(Map.of("message", "Email ou mot de passe incorrect."));
        }

        Map<String, Object> resp = new HashMap<>();
        resp.put("token", jwt.generate(u.getEmail()));
        resp.put("id", u.getId());
        resp.put("fullName", u.getFullName());
        resp.put("username", u.getUsername() != null ? u.getUsername() : u.getEmail().split("@")[0]);
        resp.put("email", u.getEmail());
        if (u.getAvatarUrl() != null) resp.put("avatarUrl", u.getAvatarUrl());

        return ResponseEntity.ok(resp);
    }
}
