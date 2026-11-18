package com.example.marvel.service;

import com.example.marvel.dto.CharacterRequest;
import com.example.marvel.dto.CharacterResponse;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterMapper;
import com.example.marvel.repository.MarvelCharacterRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CharacterService {

    private final MarvelCharacterRepository characters;
    private final CharacterMapper mapper;

    public List<CharacterResponse> findAll() {
        return characters.findAllByOrderByNameAsc().stream().map(mapper::toResponse).toList();
    }

    public CharacterResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    public CharacterResponse findBySlug(String slug) {
        return mapper.toResponse(NotFoundException.require(characters.findBySlug(slug), "Character", slug));
    }

    public boolean slugExists(String slug) {
        return characters.existsBySlug(slug);
    }

    @Transactional
    public CharacterResponse create(CharacterRequest request) {
        if (characters.existsBySlug(request.slug())) {
            throw new ConflictException("Character slug already exists: " + request.slug());
        }
        return mapper.toResponse(characters.save(mapper.toEntity(request)));
    }

    @Transactional
    public CharacterResponse update(Long id, CharacterRequest request) {
        MarvelCharacter character = require(id);
        if (!character.getSlug().equals(request.slug()) && characters.existsBySlug(request.slug())) {
            throw new ConflictException("Character slug already exists: " + request.slug());
        }
        mapper.copy(request, character);
        return mapper.toResponse(characters.save(character));
    }

    @Transactional
    public void delete(Long id) {
        characters.delete(require(id));
    }

    private MarvelCharacter require(Long id) {
        return NotFoundException.require(characters.findById(id), "Character", id);
    }
}
