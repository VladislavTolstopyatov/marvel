package com.example.marvel.dto;

import com.example.marvel.entity.UserRole;

public record AuthResponse(String token, Long id, String login, UserRole role) {
}
