package com.example.marvel.handler;

import com.example.marvel.dto.UserRequest;
import com.example.marvel.dto.UserResponse;
import com.example.marvel.entity.UserRole;
import com.example.marvel.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "Users", description = "Учётные записи. В ответе нет хеша пароля")
@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserHandler {

    private final UserService users;

    @Operation(summary = "Список пользователей")
    @GetMapping
    public List<UserResponse> findAll() {
        return users.findAll();
    }

    @Operation(summary = "Пользователь по логину")
    @GetMapping("/by-login/{login}")
    public UserResponse findByLogin(@Parameter(description = "Логин") @PathVariable String login) {
        return users.findByLogin(login);
    }

    @Operation(summary = "Проверить, занят ли логин")
    @GetMapping("/login-exists")
    public boolean loginExists(@Parameter(description = "Проверяемый логин") @RequestParam String login) {
        return users.loginExists(login);
    }

    @Operation(summary = "Проверить, есть ли пользователь с ролью")
    @GetMapping("/role-exists")
    public boolean roleExists(@Parameter(description = "USER или ADMIN") @RequestParam UserRole role) {
        return users.roleExists(role);
    }

    @Operation(summary = "Пользователь по id")
    @GetMapping("/{id}")
    public UserResponse findById(@PathVariable Long id) {
        return users.findById(id);
    }

    @Operation(summary = "Создать пользователя", description = "Пароль обязателен и сохраняется как BCrypt-хеш")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public UserResponse create(@RequestBody UserRequest request) {
        return users.create(request);
    }

    @Operation(summary = "Изменить пользователя", description = "Пустой пароль оставляет прежний хеш")
    @PutMapping("/{id}")
    public UserResponse update(@PathVariable Long id, @RequestBody UserRequest request) {
        return users.update(id, request);
    }

    @Operation(summary = "Удалить пользователя")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        users.delete(id);
    }
}
