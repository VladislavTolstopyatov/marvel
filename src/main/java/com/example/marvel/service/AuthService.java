package com.example.marvel.service;

import com.example.marvel.dto.AuthRequest;
import com.example.marvel.dto.AuthResponse;
import com.example.marvel.entity.User;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.repository.UserRepository;
import com.example.marvel.security.JwtService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwt;

    @Transactional
    public AuthResponse register(AuthRequest request) {
        requireCredentials(request);
        if (users.existsByLogin(request.login())) {
            throw new ConflictException("Login already exists: " + request.login());
        }
        User user = new User();
        user.setLogin(request.login());
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setRole(com.example.marvel.entity.UserRole.USER);
        user = users.save(user);
        return toAuthResponse(user);
    }

    public AuthResponse login(AuthRequest request) {
        requireCredentials(request);
        User user = users.findByLogin(request.login())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid login or password"));
        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid login or password");
        }
        return toAuthResponse(user);
    }

    /** Текущий пользователь из JWT-контекста. */
    public AuthResponse me() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || authentication.getPrincipal() == null
                || !(authentication.getPrincipal() instanceof String login)) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Not authenticated");
        }
        User user = users.findByLogin(login)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Unknown user"));
        return toAuthResponse(user);
    }

    private AuthResponse toAuthResponse(User user) {
        String token = jwt.issue(user.getId(), user.getLogin(), user.getRole().name());
        return new AuthResponse(token, user.getId(), user.getLogin(), user.getRole());
    }

    private void requireCredentials(AuthRequest request) {
        if (request == null || request.login() == null || request.login().isBlank()
                || request.password() == null || request.password().isBlank()) {
            throw new IllegalArgumentException("Login and password are required");
        }
    }
}
