package com.example.marvel.repository;

import com.example.marvel.entity.CharacterAlias;
import com.example.marvel.entity.MarvelCharacter;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class CharacterAliasRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private CharacterAliasRepository aliases;

    @Autowired
    private MarvelCharacterRepository characters;

    @Test
    void adminCanAddAndDeleteAliases() {
        MarvelCharacter stark = characters.save(CatalogFixtures.character("t-tony-stark", "Tony Stark"));
        aliases.save(alias(stark, "Shellhead"));
        aliases.save(alias(stark, "Iron Man"));

        assertThat(aliases.findByCharacterIdOrderByAliasAsc(stark.getId()))
                .extracting(CharacterAlias::getAlias)
                .containsExactly("Iron Man", "Shellhead");

        aliases.deleteAll(aliases.findByCharacterIdOrderByAliasAsc(stark.getId()));

        assertThat(aliases.findByCharacterIdOrderByAliasAsc(stark.getId())).isEmpty();
    }

    private static CharacterAlias alias(MarvelCharacter character, String value) {
        CharacterAlias alias = new CharacterAlias();
        alias.setCharacter(character);
        alias.setAlias(value);
        return alias;
    }
}
