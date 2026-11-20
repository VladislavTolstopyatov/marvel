package com.example.marvel.handler;

import com.example.marvel.dto.CharacterImageRequest;
import com.example.marvel.dto.CharacterImageResponse;
import com.example.marvel.service.CharacterImageService;
import io.swagger.v3.oas.annotations.Operation;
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
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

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

    @Operation(summary = "Прикрепить изображение к персонажу", description = "JSON (attach существующего mediaObjectId) либо multipart/form-data с файлом (file)")
    @PostMapping(value = "/api/character-images", consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public CharacterImageResponse createJson(@RequestBody CharacterImageRequest request) {
        return images.create(request, null);
    }

    @PostMapping(value = "/api/character-images", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public CharacterImageResponse createMultipart(
            @RequestPart("request") CharacterImageRequest request,
            @RequestPart(value = "file", required = false) MultipartFile file
    ) {
        return images.create(request, file);
    }

    @Operation(summary = "Изменить изображение персонажа", description = "JSON либо multipart/form-data: JSON-часть request + необязательный новый файл (file)")
    @PutMapping(value = "/api/character-images/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public CharacterImageResponse updateJson(@PathVariable Long id, @RequestBody CharacterImageRequest request) {
        return images.update(id, request, null);
    }

    @PutMapping(value = "/api/character-images/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public CharacterImageResponse updateMultipart(
            @PathVariable Long id,
            @RequestPart("request") CharacterImageRequest request,
            @RequestPart(value = "file", required = false) MultipartFile file
    ) {
        return images.update(id, request, file);
    }

    @Operation(summary = "Открепить изображение персонажа")
    @DeleteMapping("/api/character-images/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        images.delete(id);
    }
}
