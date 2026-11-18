package com.example.marvel.service;

import com.example.marvel.dto.CharacterRelationRequest;
import com.example.marvel.entity.CharacterRelation;
import com.example.marvel.entity.CharacterRelationKind;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterRelationMapper;
import com.example.marvel.repository.CharacterRelationRepository;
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
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CharacterRelationServiceTest {

    @Mock
    private CharacterRelationRepository relations;

    @Mock
    private MarvelCharacterRepository characters;

    private CharacterRelationService service;

    @BeforeEach
    void setUp() {
        service = new CharacterRelationService(relations, characters, new CharacterRelationMapper());
    }

    @Test
    void readsOutgoingLinksAndDiagram() {
        CharacterRelation relation = relation(5L);
        when(relations.findByCharacterId(1L)).thenReturn(List.of(relation));
        when(relations.findDiagramEdges(1L)).thenReturn(List.of(relation));

        assertEquals(CharacterRelationKind.ALLY, service.findByCharacter(1L).get(0).relation());
        assertEquals(1, service.findDiagram(1L).size());
    }

    @Test
    void rejectsSelfLink() {
        var request = new CharacterRelationRequest(1L, 1L, CharacterRelationKind.ENEMY);

        assertThrows(IllegalArgumentException.class, () -> service.create(request));
        verify(characters, never()).findById(any());
    }

    @Test
    void createsLinkBetweenTwoCharacters() {
        when(characters.findById(1L)).thenReturn(Optional.of(character(1L)));
        when(characters.findById(2L)).thenReturn(Optional.of(character(2L)));
        when(relations.save(any(CharacterRelation.class))).thenAnswer(invocation -> {
            CharacterRelation saved = invocation.getArgument(0);
            saved.setId(5L);
            return saved;
        });

        var response = service.create(new CharacterRelationRequest(1L, 2L, CharacterRelationKind.ALLY));

        assertEquals(2L, response.relatedCharacterId());
    }

    @Test
    void reportsMissingRelation() {
        when(relations.findById(9L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.delete(9L));
    }

    private MarvelCharacter character(Long id) {
        MarvelCharacter character = new MarvelCharacter();
        character.setId(id);
        return character;
    }

    private CharacterRelation relation(Long id) {
        CharacterRelation relation = new CharacterRelation();
        relation.setId(id);
        relation.setCharacter(character(1L));
        relation.setRelatedCharacter(character(2L));
        relation.setRelation(CharacterRelationKind.ALLY);
        return relation;
    }
}
