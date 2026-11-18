package com.example.marvel.service;

import com.example.marvel.dto.CrewRoleRequest;
import com.example.marvel.entity.CrewRole;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CrewRoleMapper;
import com.example.marvel.repository.CrewRoleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CrewRoleServiceTest {

    @Mock
    private CrewRoleRepository roles;

    private CrewRoleService service;

    @BeforeEach
    void setUp() {
        service = new CrewRoleService(roles, new CrewRoleMapper());
    }

    @Test
    void findsByCode() {
        when(roles.findByCode("director")).thenReturn(Optional.of(role(1L, "director", "Режиссёр")));
        when(roles.findByCode("missing")).thenReturn(Optional.empty());

        assertEquals("Режиссёр", service.findByCode("director").title());
        assertThrows(NotFoundException.class, () -> service.findByCode("missing"));
    }

    @Test
    void createsAndUpdatesRole() {
        when(roles.save(any(CrewRole.class))).thenAnswer(invocation -> {
            CrewRole saved = invocation.getArgument(0);
            if (saved.getId() == null) {
                saved.setId(2L);
            }
            return saved;
        });

        assertEquals("composer", service.create(new CrewRoleRequest("composer", "Композитор")).code());

        CrewRole existing = role(2L, "composer", "Композитор");
        when(roles.findById(2L)).thenReturn(Optional.of(existing));
        assertEquals("Композитор фильма", service.update(2L, new CrewRoleRequest("composer", "Композитор фильма")).title());
    }

    private CrewRole role(Long id, String code, String title) {
        CrewRole role = new CrewRole();
        role.setId(id);
        role.setCode(code);
        role.setTitle(title);
        return role;
    }
}
