package com.example.marvel.service;

import com.example.marvel.dto.CharacterAliasRequest;
import com.example.marvel.entity.CharacterAlias;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterAliasMapper;
import com.example.marvel.repository.CharacterAliasRepository;
import com.example.marvel.repository.MarvelCharacterRepository;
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
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CharacterAliasServiceTest {

    @Mock
    private CharacterAliasRepository aliases;

    @Mock
    private MarvelCharacterRepository characters;

    private CharacterAliasService service;

    @BeforeEach
    void setUp() {
        service = new CharacterAliasService(aliases, characters, new CharacterAliasMapper());
    }

    @Test
    void listsAliasesOfCharacter() {
        CharacterAlias alias = alias(4L, character(1L), "Shellhead");
        when(aliases.findByCharacterIdOrderByAliasAsc(1L)).thenReturn(List.of(alias));

        assertEquals("Shellhead", service.findByCharacter(1L).get(0).alias());
    }

    @Test
    void createsAliasForExistingCharacter() {
        when(characters.findById(1L)).thenReturn(Optional.of(character(1L)));
        when(aliases.save(any(CharacterAlias.class))).thenAnswer(invocation -> {
            CharacterAlias saved = invocation.getArgument(0);
            saved.setId(4L);
            return saved;
        });

        var response = service.create(new CharacterAliasRequest(1L, "Shellhead"));

        assertEquals(1L, response.characterId());
        assertEquals("Shellhead", response.alias());
    }

    @Test
    void reportsMissingCharacterAndAlias() {
        when(characters.findById(9L)).thenReturn(Optional.empty());
        when(aliases.findById(8L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.create(new CharacterAliasRequest(9L, "Shellhead")));
        assertThrows(NotFoundException.class, () -> service.findById(8L));
    }

    private MarvelCharacter character(Long id) {
        MarvelCharacter character = new MarvelCharacter();
        character.setId(id);
        character.setSlug("iron-man");
        character.setName("Iron Man");
        return character;
    }

    private CharacterAlias alias(Long id, MarvelCharacter character, String value) {
        CharacterAlias alias = new CharacterAlias();
        alias.setId(id);
        alias.setCharacter(character);
        alias.setAlias(value);
        return alias;
    }
}
