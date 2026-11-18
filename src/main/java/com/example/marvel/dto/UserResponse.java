package com.example.marvel.dto;

import com.example.marvel.entity.UserRole;

public record UserResponse(Long id, String login, UserRole role) {
}
