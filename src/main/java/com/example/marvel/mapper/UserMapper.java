package com.example.marvel.mapper;

import com.example.marvel.dto.UserResponse;
import com.example.marvel.entity.User;
import com.example.marvel.entity.UserRole;
import org.springframework.stereotype.Component;

@Component
public class UserMapper {

    public UserResponse toResponse(User user) {
        return new UserResponse(user.getId(), user.getLogin(), user.getRole());
    }

    public UserRole roleOrDefault(UserRole role) {
        return role == null ? UserRole.USER : role;
    }
}
