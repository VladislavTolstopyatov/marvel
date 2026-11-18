package com.example.marvel.dto;

import com.example.marvel.entity.UserRole;

public record UserRequest(String login, String password, UserRole role) {
}
