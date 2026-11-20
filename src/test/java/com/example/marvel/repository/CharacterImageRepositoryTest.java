package com.example.marvel.repository;

import com.example.marvel.entity.CharacterImage;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.ProfileImageRole;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class CharacterImageRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private CharacterImageRepository images;

    @Autowired
    private MarvelCharacterRepository characters;

    @Autowired
    private MediaObjectRepository mediaObjects;

    @Test
    void findsPrimaryPortraitOfCharacter() {
        MarvelCharacter character = characters.save(CatalogFixtures.character("t-tony-stark", "Tony Stark"));
        CharacterImage portrait = images.save(image(character, "characters/1/portrait.webp", true));

        assertThat(images.findByCharacterIdOrderBySortOrderAsc(character.getId())).containsExactly(portrait);
        assertThat(images.findByCharacterIdAndPrimaryTrue(character.getId())).contains(portrait);
    }

    @Test
    void adminCanDeleteCharacterImage() {
        MarvelCharacter character = characters.save(CatalogFixtures.character("t-tony-stark", "Tony Stark"));
        CharacterImage portrait = images.save(image(character, "characters/1/portrait.webp", true));

        images.deleteById(portrait.getId());

        assertThat(images.findByCharacterIdAndPrimaryTrue(character.getId())).isEmpty();
    }

    private CharacterImage image(MarvelCharacter character, String key, boolean primary) {
        CharacterImage image = new CharacterImage();
        image.setCharacter(character);
        image.setMediaObject(mediaObjects.save(CatalogFixtures.media(key, "image/webp")));
        image.setRole(ProfileImageRole.PORTRAIT);
        image.setSortOrder(0);
        image.setPrimary(primary);
        return image;
    }
}
