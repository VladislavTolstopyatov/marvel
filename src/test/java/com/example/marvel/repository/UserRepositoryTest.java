package com.example.marvel.repository;

import com.example.marvel.entity.User;
import com.example.marvel.entity.UserRole;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class UserRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private UserRepository users;

    @Test
    void storesLoginPasswordHashAndRole() {
        users.save(user("reader", UserRole.USER));
        users.save(user("root", UserRole.ADMIN));

        assertThat(users.existsByLogin("reader")).isTrue();
        assertThat(users.findByLogin("root")).get().extracting(User::getRole).isEqualTo(UserRole.ADMIN);
        assertThat(users.existsByRole(UserRole.ADMIN)).isTrue();
        assertThat(users.findByLogin("root").orElseThrow().getPasswordHash()).isEqualTo("hash-root");
    }

    @Test
    void adminCanChangeRoleAndDeleteUser() {
        User user = users.save(user("editor", UserRole.USER));
        user.setRole(UserRole.ADMIN);
        users.save(user);

        assertThat(users.findByLogin("editor")).get().extracting(User::getRole).isEqualTo(UserRole.ADMIN);

        users.deleteById(user.getId());

        assertThat(users.existsByLogin("editor")).isFalse();
    }

    private static User user(String login, UserRole role) {
        User user = new User();
        user.setLogin(login);
        user.setPasswordHash("hash-" + login);
        user.setRole(role);
        return user;
    }
}
