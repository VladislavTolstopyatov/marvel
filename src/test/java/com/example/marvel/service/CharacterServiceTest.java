package com.example.marvel.service;

import com.example.marvel.dto.CharacterRequest;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterMapper;
import com.example.marvel.repository.CharacterImageRepository;
import com.example.marvel.repository.MarvelCharacterRepository;
import com.example.marvel.repository.MediaObjectRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CharacterServiceTest {

    @Mock
    private MarvelCharacterRepository characters;

    @Mock
    private MediaStorageService storage;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private CharacterImageRepository characterImages;

    private CharacterService service;

    @BeforeEach
    void setUp() {
        service = new CharacterService(characters, new CharacterMapper(), storage, mediaObjects, characterImages);
    }

    @Test
    void listsByNameAndFindsById() {
        MarvelCharacter character = character(1L, "iron-man");
        when(characters.findAllByOrderByNameAsc()).thenReturn(List.of(character));
        when(characters.findById(1L)).thenReturn(Optional.of(character));

        assertEquals("Iron Man", service.findAll().get(0).name());
        assertEquals("Tony Stark", service.findById(1L).realName());
    }

    @Test
    void rejectsDuplicateSlugOnCreate() {
        when(characters.existsBySlug("iron-man")).thenReturn(true);

        assertThrows(ConflictException.class, () -> service.create(request("iron-man"), null));
    }

    @Test
    void deletesExistingCharacter() {
        MarvelCharacter character = character(1L, "iron-man");
        when(characters.findById(1L)).thenReturn(Optional.of(character));
        when(characters.findById(9L)).thenReturn(Optional.empty());

        service.delete(1L);

        verify(characters).delete(character);
        assertThrows(NotFoundException.class, () -> service.delete(9L));
    }

    @Test
    void allowsUpdateThatKeepsSlug() {
        MarvelCharacter character = character(1L, "iron-man");
        when(characters.findById(1L)).thenReturn(Optional.of(character));
        when(characters.save(any(MarvelCharacter.class))).thenAnswer(invocation -> invocation.getArgument(0));

        assertEquals("Genius", service.update(1L, new CharacterRequest(
                "iron-man", "Iron Man", "Tony Stark", "Genius", "human", null
        ), null).biography());
    }

    private CharacterRequest request(String slug) {
        return new CharacterRequest(slug, "Iron Man", "Tony Stark", null, "human", null);
    }

    private MarvelCharacter character(Long id, String slug) {
        MarvelCharacter character = new MarvelCharacter();
        character.setId(id);
        character.setSlug(slug);
        character.setName("Iron Man");
        character.setRealName("Tony Stark");
        return character;
    }
}
