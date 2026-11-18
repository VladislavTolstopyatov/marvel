package com.example.marvel.handler;

import com.example.marvel.dto.PersonImageRequest;
import com.example.marvel.dto.PersonImageResponse;
import com.example.marvel.service.PersonImageService;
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

    @Operation(summary = "Прикрепить изображение к человеку")
    @PostMapping("/api/person-images")
    @ResponseStatus(HttpStatus.CREATED)
    public PersonImageResponse create(@RequestBody PersonImageRequest request) {
        return images.create(request);
    }

    @Operation(summary = "Изменить изображение человека")
    @PutMapping("/api/person-images/{id}")
    public PersonImageResponse update(@PathVariable Long id, @RequestBody PersonImageRequest request) {
        return images.update(id, request);
    }

    @Operation(summary = "Открепить изображение человека")
    @DeleteMapping("/api/person-images/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        images.delete(id);
    }
}
