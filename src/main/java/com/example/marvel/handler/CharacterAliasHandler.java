package com.example.marvel.handler;

import com.example.marvel.dto.CharacterAliasRequest;
import com.example.marvel.dto.CharacterAliasResponse;
import com.example.marvel.service.CharacterAliasService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "Character aliases", description = "Псевдонимы персонажей")
@RestController
@RequiredArgsConstructor
public class CharacterAliasHandler {

    private final CharacterAliasService aliases;

    @Operation(summary = "Псевдонимы персонажа")
    @GetMapping("/api/characters/{characterId}/aliases")
    public List<CharacterAliasResponse> findByCharacter(@PathVariable Long characterId) {
        return aliases.findByCharacter(characterId);
    }

    @Operation(summary = "Псевдоним по id")
    @GetMapping("/api/character-aliases/{id}")
    public CharacterAliasResponse findById(@PathVariable Long id) {
        return aliases.findById(id);
    }

    @Operation(summary = "Добавить псевдоним")
    @PostMapping("/api/character-aliases")
    @ResponseStatus(HttpStatus.CREATED)
    public CharacterAliasResponse create(@RequestBody CharacterAliasRequest request) {
        return aliases.create(request);
    }

    @Operation(summary = "Изменить псевдоним")
    @PutMapping("/api/character-aliases/{id}")
    public CharacterAliasResponse update(@PathVariable Long id, @RequestBody CharacterAliasRequest request) {
        return aliases.update(id, request);
    }

    @Operation(summary = "Удалить псевдоним")
    @DeleteMapping("/api/character-aliases/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        aliases.delete(id);
    }
}
