package com.example.marvel.service;

import com.example.marvel.dto.UserRequest;
import com.example.marvel.entity.User;
import com.example.marvel.entity.UserRole;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.UserMapper;
import com.example.marvel.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class UserServiceTest {

    @Mock
    private UserRepository users;

    @Mock
    private PasswordEncoder passwordEncoder;

    private UserService service;

    @BeforeEach
    void setUp() {
        service = new UserService(users, new UserMapper(), passwordEncoder);
    }

    @Test
    void createsUserWithEncodedPasswordAndDefaultRole() {
        when(users.existsByLogin("tony")).thenReturn(false);
        when(passwordEncoder.encode("secret")).thenReturn("hash");
        when(users.save(any(User.class))).thenAnswer(invocation -> {
            User saved = invocation.getArgument(0);
            saved.setId(1L);
            return saved;
        });

        var response = service.create(new UserRequest("tony", "secret", null));

        assertEquals(1L, response.id());
        assertEquals(UserRole.USER, response.role());
        ArgumentCaptor<User> saved = ArgumentCaptor.forClass(User.class);
        verify(users).save(saved.capture());
        assertEquals("hash", saved.getValue().getPasswordHash());
    }

    @Test
    void rejectsBlankPasswordAndDuplicateLogin() {
        assertThrows(IllegalArgumentException.class, () -> service.create(new UserRequest("tony", "  ", UserRole.ADMIN)));

        when(users.existsByLogin("tony")).thenReturn(true);
        assertThrows(ConflictException.class, () -> service.create(new UserRequest("tony", "secret", UserRole.ADMIN)));
        verify(users, never()).save(any());
    }

    @Test
    void keepsHashWhenUpdatePasswordIsBlank() {
        User user = user(1L, "tony", "old");
        when(users.findById(1L)).thenReturn(Optional.of(user));
        when(users.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

        var response = service.update(1L, new UserRequest("tony", " ", UserRole.ADMIN));

        assertEquals(UserRole.ADMIN, response.role());
        assertEquals("old", user.getPasswordHash());
        verify(passwordEncoder, never()).encode(any());
    }

    @Test
    void replacesHashAndRejectsTakenLogin() {
        User user = user(1L, "tony", "old");
        when(users.findById(1L)).thenReturn(Optional.of(user));
        when(passwordEncoder.encode("new")).thenReturn("new-hash");
        when(users.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

        service.update(1L, new UserRequest("tony", "new", UserRole.USER));
        assertEquals("new-hash", user.getPasswordHash());

        when(users.existsByLogin("pepper")).thenReturn(true);
        assertThrows(ConflictException.class, () -> service.update(1L, new UserRequest("pepper", null, UserRole.USER)));
    }

    @Test
    void readsLoginAndRoleFlags() {
        when(users.findByLogin("tony")).thenReturn(Optional.of(user(1L, "tony", "hash")));
        when(users.findByLogin("missing")).thenReturn(Optional.empty());
        when(users.existsByLogin("tony")).thenReturn(true);
        when(users.existsByRole(UserRole.ADMIN)).thenReturn(false);

        assertEquals("tony", service.findByLogin("tony").login());
        assertTrue(service.loginExists("tony"));
        assertFalse(service.roleExists(UserRole.ADMIN));
        assertThrows(NotFoundException.class, () -> service.findByLogin("missing"));
    }

    private User user(Long id, String login, String hash) {
        User user = new User();
        user.setId(id);
        user.setLogin(login);
        user.setPasswordHash(hash);
        user.setRole(UserRole.USER);
        return user;
    }
}
