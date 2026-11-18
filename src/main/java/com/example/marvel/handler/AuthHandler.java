package com.example.marvel.handler;

import com.example.marvel.dto.AuthRequest;
import com.example.marvel.dto.AuthResponse;
import com.example.marvel.service.AuthService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Auth", description = "Регистрация, вход и текущий пользователь")
@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthHandler {

    private final AuthService auth;

    @Operation(summary = "Зарегистрироваться", description = "Создаёт пользователя с ролью USER и сразу выдаёт токен")
    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public AuthResponse register(@RequestBody AuthRequest request) {
        return auth.register(request);
    }

    @Operation(summary = "Войти", description = "Проверяет логин и пароль, выдаёт JWT-токен")
    @PostMapping("/login")
    public AuthResponse login(@RequestBody AuthRequest request) {
        return auth.login(request);
    }

    @Operation(summary = "Текущий пользователь")
    @GetMapping("/me")
    public AuthResponse me() {
        return auth.me();
    }
}
