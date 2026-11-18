package com.example.marvel.config;

import com.example.marvel.entity.User;
import com.example.marvel.entity.UserRole;
import com.example.marvel.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

/**
 * Создаёт стартового админа admin/admin, если пользователя с ролью ADMIN ещё нет.
 * Пароль меняется через админку (Пользователи).
 */
@Configuration
@RequiredArgsConstructor
@Slf4j
public class AdminSeeder {

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;

    @Bean
    public ApplicationRunner seedAdmin() {
        return args -> {
            if (users.existsByRole(UserRole.ADMIN)) {
                return;
            }
            User admin = new User();
            admin.setLogin("admin");
            admin.setPasswordHash(passwordEncoder.encode("admin"));
            admin.setRole(UserRole.ADMIN);
            users.save(admin);
            log.info("Seeded default admin user 'admin' with password 'admin' — change it in the admin panel");
        };
    }
}
