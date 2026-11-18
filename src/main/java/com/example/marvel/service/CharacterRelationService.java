package com.example.marvel.service;

import com.example.marvel.dto.CharacterRelationRequest;
import com.example.marvel.dto.CharacterRelationResponse;
import com.example.marvel.entity.CharacterRelation;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterRelationMapper;
import com.example.marvel.repository.CharacterRelationRepository;
import com.example.marvel.repository.MarvelCharacterRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CharacterRelationService {

    private final CharacterRelationRepository relations;
    private final MarvelCharacterRepository characters;
    private final CharacterRelationMapper mapper;

    public List<CharacterRelationResponse> findByCharacter(Long characterId) {
        return relations.findByCharacterId(characterId).stream().map(mapper::toResponse).toList();
    }

    public List<CharacterRelationResponse> findDiagram(Long characterId) {
        return relations.findDiagramEdges(characterId).stream().map(mapper::toResponse).toList();
    }

    public CharacterRelationResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public CharacterRelationResponse create(CharacterRelationRequest request) {
        requireDifferent(request.characterId(), request.relatedCharacterId());
        CharacterRelation relation = new CharacterRelation();
        apply(request, relation);
        return mapper.toResponse(relations.save(relation));
    }

    @Transactional
    public CharacterRelationResponse update(Long id, CharacterRelationRequest request) {
        requireDifferent(request.characterId(), request.relatedCharacterId());
        CharacterRelation relation = require(id);
        apply(request, relation);
        return mapper.toResponse(relations.save(relation));
    }

    @Transactional
    public void delete(Long id) {
        relations.delete(require(id));
    }

    private void apply(CharacterRelationRequest request, CharacterRelation relation) {
        relation.setCharacter(character(request.characterId()));
        relation.setRelatedCharacter(character(request.relatedCharacterId()));
        relation.setRelation(request.relation());
    }

    private void requireDifferent(Long characterId, Long relatedCharacterId) {
        if (characterId != null && characterId.equals(relatedCharacterId)) {
            throw new IllegalArgumentException("A character cannot be related to itself");
        }
    }

    private CharacterRelation require(Long id) {
        return NotFoundException.require(relations.findById(id), "Character relation", id);
    }

    private MarvelCharacter character(Long id) {
        return NotFoundException.require(characters.findById(id), "Character", id);
    }
}
