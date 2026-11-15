package com.example.marvel.repository;

import com.example.marvel.entity.CrewRole;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class CrewRoleRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private CrewRoleRepository roles;

    @Test
    void findsSeededDirectorRole() {
        assertThat(roles.findByCode("director")).get().extracting(CrewRole::getTitle).isEqualTo("Режиссёр");
    }

    @Test
    void adminCanAddAndDeleteRole() {
        CrewRole role = new CrewRole();
        role.setCode("editor");
        role.setTitle("Монтажёр");
        Long id = roles.save(role).getId();

        roles.deleteById(id);

        assertThat(roles.findByCode("editor")).isEmpty();
    }
}
