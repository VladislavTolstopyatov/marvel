package com.example.marvel.service;

import com.example.marvel.dto.UserRequest;
import com.example.marvel.dto.UserResponse;
import com.example.marvel.entity.User;
import com.example.marvel.entity.UserRole;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.UserMapper;
import com.example.marvel.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class UserService {

    private final UserRepository users;
    private final UserMapper mapper;
    private final PasswordEncoder passwordEncoder;

    public List<UserResponse> findAll() {
        return users.findAll().stream().map(mapper::toResponse).toList();
    }

    public UserResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    public UserResponse findByLogin(String login) {
        return mapper.toResponse(NotFoundException.require(users.findByLogin(login), "User", login));
    }

    public boolean loginExists(String login) {
        return users.existsByLogin(login);
    }

    public boolean roleExists(UserRole role) {
        return users.existsByRole(role);
    }

    @Transactional
    public UserResponse create(UserRequest request) {
        if (request.password() == null || request.password().isBlank()) {
            throw new IllegalArgumentException("Password is required");
        }
        if (users.existsByLogin(request.login())) {
            throw new ConflictException("Login already exists: " + request.login());
        }
        User user = new User();
        user.setLogin(request.login());
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setRole(mapper.roleOrDefault(request.role()));
        return mapper.toResponse(users.save(user));
    }

    @Transactional
    public UserResponse update(Long id, UserRequest request) {
        User user = require(id);
        if (!user.getLogin().equals(request.login()) && users.existsByLogin(request.login())) {
            throw new ConflictException("Login already exists: " + request.login());
        }
        user.setLogin(request.login());
        user.setRole(mapper.roleOrDefault(request.role()));
        if (request.password() != null && !request.password().isBlank()) {
            user.setPasswordHash(passwordEncoder.encode(request.password()));
        }
        return mapper.toResponse(users.save(user));
    }

    @Transactional
    public void delete(Long id) {
        users.delete(require(id));
    }

    private User require(Long id) {
        return NotFoundException.require(users.findById(id), "User", id);
    }
}
