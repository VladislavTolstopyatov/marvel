package com.example.marvel.handler;

import com.example.marvel.dto.PersonImageRequest;
import com.example.marvel.dto.PersonImageResponse;
import com.example.marvel.service.PersonImageService;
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

@Tag(name = "Person images", description = "Портреты и галерея людей")
@RestController
@RequiredArgsConstructor
public class PersonImageHandler {

    private final PersonImageService images;

    @Operation(summary = "Изображения человека")
    @GetMapping("/api/people/{personId}/images")
    public List<PersonImageResponse> findByPerson(@PathVariable Long personId) {
        return images.findByPerson(personId);
    }

    @Operation(summary = "Основной портрет человека")
    @GetMapping("/api/people/{personId}/images/primary")
    public PersonImageResponse findPrimary(@PathVariable Long personId) {
        return images.findPrimary(personId);
    }

    @Operation(summary = "Изображение человека по id")
    @GetMapping("/api/person-images/{id}")
    public PersonImageResponse findById(@PathVariable Long id) {
        return images.findById(id);
    }

    @Operation(summary = "Прикрепить изображение к человеку", description = "JSON (attach существующего mediaObjectId) либо multipart/form-data с файлом (file)")
    @PostMapping(value = "/api/person-images", consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public PersonImageResponse createJson(@RequestBody PersonImageRequest request) {
        return images.create(request, null);
    }

    @PostMapping(value = "/api/person-images", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public PersonImageResponse createMultipart(
            @RequestPart("request") PersonImageRequest request,
            @RequestPart(value = "file", required = false) MultipartFile file
    ) {
        return images.create(request, file);
    }

    @Operation(summary = "Изменить изображение человека", description = "JSON либо multipart/form-data: JSON-часть request + необязательный новый файл (file)")
    @PutMapping(value = "/api/person-images/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public PersonImageResponse updateJson(@PathVariable Long id, @RequestBody PersonImageRequest request) {
        return images.update(id, request, null);
    }

    @PutMapping(value = "/api/person-images/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public PersonImageResponse updateMultipart(
            @PathVariable Long id,
            @RequestPart("request") PersonImageRequest request,
            @RequestPart(value = "file", required = false) MultipartFile file
    ) {
        return images.update(id, request, file);
    }

    @Operation(summary = "Открепить изображение человека")
    @DeleteMapping("/api/person-images/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        images.delete(id);
    }
}
