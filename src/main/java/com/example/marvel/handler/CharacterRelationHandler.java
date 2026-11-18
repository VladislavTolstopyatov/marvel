package com.example.marvel.handler;

import com.example.marvel.dto.CharacterRelationRequest;
import com.example.marvel.dto.CharacterRelationResponse;
import com.example.marvel.service.CharacterRelationService;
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

@Tag(name = "Character relations", description = "Связи персонажей и диаграмма в обе стороны")
@RestController
@RequiredArgsConstructor
public class CharacterRelationHandler {

    private final CharacterRelationService relations;

    @Operation(summary = "Исходящие связи персонажа")
    @GetMapping("/api/characters/{characterId}/relations")
    public List<CharacterRelationResponse> findByCharacter(@PathVariable Long characterId) {
        return relations.findByCharacter(characterId);
    }

    @Operation(summary = "Диаграмма связей персонажа в обе стороны")
    @GetMapping("/api/characters/{characterId}/diagram")
    public List<CharacterRelationResponse> findDiagram(@PathVariable Long characterId) {
        return relations.findDiagram(characterId);
    }

    @Operation(summary = "Связь персонажей по id")
    @GetMapping("/api/character-relations/{id}")
    public CharacterRelationResponse findById(@PathVariable Long id) {
        return relations.findById(id);
    }

    @Operation(summary = "Создать связь персонажей")
    @PostMapping("/api/character-relations")
    @ResponseStatus(HttpStatus.CREATED)
    public CharacterRelationResponse create(@RequestBody CharacterRelationRequest request) {
        return relations.create(request);
    }

    @Operation(summary = "Изменить связь персонажей")
    @PutMapping("/api/character-relations/{id}")
    public CharacterRelationResponse update(@PathVariable Long id, @RequestBody CharacterRelationRequest request) {
        return relations.update(id, request);
    }

    @Operation(summary = "Удалить связь персонажей")
    @DeleteMapping("/api/character-relations/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        relations.delete(id);
    }
}
