package com.example.marvel.handler;

import com.example.marvel.dto.CharacterImageRequest;
import com.example.marvel.dto.CharacterImageResponse;
import com.example.marvel.service.CharacterImageService;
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

@Tag(name = "Character images", description = "Портреты и галерея персонажей")
@RestController
@RequiredArgsConstructor
public class CharacterImageHandler {

    private final CharacterImageService images;

    @Operation(summary = "Изображения персонажа")
    @GetMapping("/api/characters/{characterId}/images")
    public List<CharacterImageResponse> findByCharacter(@PathVariable Long characterId) {
        return images.findByCharacter(characterId);
    }

    @Operation(summary = "Основной портрет персонажа")
    @GetMapping("/api/characters/{characterId}/images/primary")
    public CharacterImageResponse findPrimary(@PathVariable Long characterId) {
        return images.findPrimary(characterId);
    }

    @Operation(summary = "Изображение персонажа по id")
    @GetMapping("/api/character-images/{id}")
    public CharacterImageResponse findById(@PathVariable Long id) {
        return images.findById(id);
    }

    @Operation(summary = "Прикрепить изображение к персонажу")
    @PostMapping("/api/character-images")
    @ResponseStatus(HttpStatus.CREATED)
    public CharacterImageResponse create(@RequestBody CharacterImageRequest request) {
        return images.create(request);
    }

    @Operation(summary = "Изменить изображение персонажа")
    @PutMapping("/api/character-images/{id}")
    public CharacterImageResponse update(@PathVariable Long id, @RequestBody CharacterImageRequest request) {
        return images.update(id, request);
    }

    @Operation(summary = "Открепить изображение персонажа")
    @DeleteMapping("/api/character-images/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        images.delete(id);
    }
}
