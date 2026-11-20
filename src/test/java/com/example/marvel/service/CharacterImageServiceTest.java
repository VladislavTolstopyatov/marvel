package com.example.marvel.service;

import com.example.marvel.dto.CharacterImageRequest;
import com.example.marvel.entity.CharacterImage;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.ProfileImageRole;
import com.example.marvel.mapper.CharacterImageMapper;
import com.example.marvel.repository.CharacterImageRepository;
import com.example.marvel.repository.MarvelCharacterRepository;
import com.example.marvel.repository.MediaObjectRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CharacterImageServiceTest {

    @Mock
    private CharacterImageRepository images;

    @Mock
    private MarvelCharacterRepository characters;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private MediaStorageService storage;

    private CharacterImageService service;

    @BeforeEach
    void setUp() {
        service = new CharacterImageService(images, characters, mediaObjects, new CharacterImageMapper(), storage);
    }

    @Test
    void findsPrimaryPortrait() {
        when(images.findByCharacterIdAndPrimaryTrue(1L)).thenReturn(Optional.of(image()));

        assertTrue(service.findPrimary(1L).primary());
    }

    @Test
    void defaultsRoleAndSortOrder() {
        when(characters.findById(1L)).thenReturn(Optional.of(character()));
        when(mediaObjects.findById(2L)).thenReturn(Optional.of(media()));
        when(images.save(org.mockito.ArgumentMatchers.any(CharacterImage.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        service.create(new CharacterImageRequest(1L, 2L, null, "face", null, false), null);

        ArgumentCaptor<CharacterImage> saved = ArgumentCaptor.forClass(CharacterImage.class);
        verify(images).save(saved.capture());
        assertEquals(ProfileImageRole.PORTRAIT, saved.getValue().getRole());
        assertEquals(0, saved.getValue().getSortOrder());
    }

    @Test
    void listsImages() {
        when(images.findByCharacterIdOrderBySortOrderAsc(1L)).thenReturn(List.of(image()));

        assertEquals(1L, service.findByCharacter(1L).get(0).characterId());
    }

    private MarvelCharacter character() {
        MarvelCharacter character = new MarvelCharacter();
        character.setId(1L);
        return character;
    }

    private MediaObject media() {
        MediaObject media = new MediaObject();
        media.setId(2L);
        return media;
    }

    private CharacterImage image() {
        CharacterImage image = new CharacterImage();
        image.setId(6L);
        image.setCharacter(character());
        image.setMediaObject(media());
        image.setRole(ProfileImageRole.PORTRAIT);
        image.setSortOrder(0);
        image.setPrimary(true);
        return image;
    }
}
