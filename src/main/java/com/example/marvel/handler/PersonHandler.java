package com.example.marvel.handler;

import com.example.marvel.dto.PersonRequest;
import com.example.marvel.dto.PersonResponse;
import com.example.marvel.service.PersonService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "People", description = "Актёры и другие люди каталога")
@RestController
@RequestMapping("/api/people")
@RequiredArgsConstructor
public class PersonHandler {

    private final PersonService people;

    @Operation(summary = "Список людей по имени")
    @GetMapping
    public List<PersonResponse> findAll() {
        return people.findAll();
    }

    @Operation(summary = "Человек по slug")
    @GetMapping("/by-slug/{slug}")
    public PersonResponse findBySlug(@Parameter(description = "Уникальный slug") @PathVariable String slug) {
        return people.findBySlug(slug);
    }

    @Operation(summary = "Проверить, занят ли slug человека")
    @GetMapping("/slug-exists")
    public boolean slugExists(@Parameter(description = "Проверяемый slug") @RequestParam String slug) {
        return people.slugExists(slug);
    }

    @Operation(summary = "Человек по id")
    @GetMapping("/{id}")
    public PersonResponse findById(@PathVariable Long id) {
        return people.findById(id);
    }

    @Operation(summary = "Создать человека")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PersonResponse create(@RequestBody PersonRequest request) {
        return people.create(request);
    }

    @Operation(summary = "Изменить человека")
    @PutMapping("/{id}")
    public PersonResponse update(@PathVariable Long id, @RequestBody PersonRequest request) {
        return people.update(id, request);
    }

    @Operation(summary = "Удалить человека")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        people.delete(id);
    }
}
