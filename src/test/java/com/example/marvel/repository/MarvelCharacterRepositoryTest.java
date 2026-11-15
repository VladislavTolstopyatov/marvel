package com.example.marvel.repository;

import com.example.marvel.entity.MarvelCharacter;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class MarvelCharacterRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MarvelCharacterRepository characters;

    @Test
    void listsCharactersByName() {
        characters.save(CatalogFixtures.character("tony-stark", "Tony Stark"));
        characters.save(CatalogFixtures.character("pepper-potts", "Pepper Potts"));

        assertThat(characters.existsBySlug("tony-stark")).isTrue();
        assertThat(characters.findAllByOrderByNameAsc())
                .extracting(MarvelCharacter::getName)
                .containsExactly("Pepper Potts", "Tony Stark");
    }

    @Test
    void adminCanDeleteCharacter() {
        MarvelCharacter character = characters.save(CatalogFixtures.character("peter-parker", "Peter Parker"));

        characters.deleteById(character.getId());

        assertThat(characters.findBySlug("peter-parker")).isEmpty();
    }
}
