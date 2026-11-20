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
        characters.save(CatalogFixtures.character("t-tony-stark", "Tony Stark"));
        characters.save(CatalogFixtures.character("t-pepper-potts", "Pepper Potts"));

        assertThat(characters.existsBySlug("t-tony-stark")).isTrue();
        assertThat(characters.findAllByOrderByNameAsc())
                .extracting(MarvelCharacter::getName)
                .contains("Pepper Potts", "Tony Stark");
    }

    @Test
    void adminCanDeleteCharacter() {
        MarvelCharacter character = characters.save(CatalogFixtures.character("t-peter-parker", "Peter Parker"));

        characters.deleteById(character.getId());

        assertThat(characters.findBySlug("t-peter-parker")).isEmpty();
    }
}
