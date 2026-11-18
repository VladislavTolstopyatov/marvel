package com.example.marvel.service;

import com.example.marvel.dto.CharacterAliasRequest;
import com.example.marvel.dto.CharacterAliasResponse;
import com.example.marvel.entity.CharacterAlias;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterAliasMapper;
import com.example.marvel.repository.CharacterAliasRepository;
import com.example.marvel.repository.MarvelCharacterRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CharacterAliasService {

    private final CharacterAliasRepository aliases;
    private final MarvelCharacterRepository characters;
    private final CharacterAliasMapper mapper;

    public List<CharacterAliasResponse> findByCharacter(Long characterId) {
        return aliases.findByCharacterIdOrderByAliasAsc(characterId).stream().map(mapper::toResponse).toList();
    }

    public CharacterAliasResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public CharacterAliasResponse create(CharacterAliasRequest request) {
        CharacterAlias alias = new CharacterAlias();
        alias.setCharacter(character(request.characterId()));
        alias.setAlias(request.alias());
        return mapper.toResponse(aliases.save(alias));
    }

    @Transactional
    public CharacterAliasResponse update(Long id, CharacterAliasRequest request) {
        CharacterAlias alias = require(id);
        alias.setCharacter(character(request.characterId()));
        alias.setAlias(request.alias());
        return mapper.toResponse(aliases.save(alias));
    }

    @Transactional
    public void delete(Long id) {
        aliases.delete(require(id));
    }

    private CharacterAlias require(Long id) {
        return NotFoundException.require(aliases.findById(id), "Alias", id);
    }

    private MarvelCharacter character(Long id) {
        return NotFoundException.require(characters.findById(id), "Character", id);
    }
}
