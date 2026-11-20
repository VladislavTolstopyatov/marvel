package com.example.marvel.handler;

import com.example.marvel.dto.CharacterRequest;
import com.example.marvel.dto.CharacterResponse;
import com.example.marvel.service.CharacterService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Tag(name = "Characters", description = "Персонажи каталога")
@RestController
@RequestMapping("/api/characters")
@RequiredArgsConstructor
public class CharacterHandler {

    private final CharacterService characters;

    @Operation(summary = "Список персонажей по имени")
    @GetMapping
    public List<CharacterResponse> findAll() {
        return characters.findAll();
    }

    @Operation(summary = "Персонаж по slug")
    @GetMapping("/by-slug/{slug}")
    public CharacterResponse findBySlug(@Parameter(description = "Уникальный slug") @PathVariable String slug) {
        return characters.findBySlug(slug);
    }

    @Operation(summary = "Проверить, занят ли slug персонажа")
    @GetMapping("/slug-exists")
    public boolean slugExists(@Parameter(description = "Проверяемый slug") @RequestParam String slug) {
        return characters.slugExists(slug);
    }

    @Operation(summary = "Персонаж по id")
    @GetMapping("/{id}")
    public CharacterResponse findById(@PathVariable Long id) {
        return characters.findById(id);
    }

    @Operation(summary = "Создать персонажа", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательный портрет (file)")
    @PostMapping(consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public CharacterResponse createJson(@RequestBody CharacterRequest request) {
        return characters.create(request, null);
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public CharacterResponse createMultipart(
            @RequestPart("request") CharacterRequest request,
            @RequestPart(value = "file", required = false) MultipartFile portrait
    ) {
        return characters.create(request, portrait);
    }

    @Operation(summary = "Изменить персонажа", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательный новый портрет (file)")
    @PutMapping(value = "/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public CharacterResponse updateJson(@PathVariable Long id, @RequestBody CharacterRequest request) {
        return characters.update(id, request, null);
    }

    @PutMapping(value = "/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public CharacterResponse updateMultipart(
            @PathVariable Long id,
            @RequestPart("request") CharacterRequest request,
            @RequestPart(value = "file", required = false) MultipartFile portrait
    ) {
        return characters.update(id, request, portrait);
    }

    @Operation(summary = "Удалить персонажа")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        characters.delete(id);
    }
}
