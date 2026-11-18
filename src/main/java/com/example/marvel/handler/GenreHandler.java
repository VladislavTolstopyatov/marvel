package com.example.marvel.handler;

import com.example.marvel.dto.GenreRequest;
import com.example.marvel.dto.GenreResponse;
import com.example.marvel.service.GenreService;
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

@Tag(name = "Genres", description = "Жанры фильмов")
@RestController
@RequestMapping("/api/genres")
@RequiredArgsConstructor
public class GenreHandler {

    private final GenreService genres;

    @Operation(summary = "Список жанров по имени")
    @GetMapping
    public List<GenreResponse> findAll() {
        return genres.findAll();
    }

    @Operation(summary = "Жанр по slug")
    @GetMapping("/by-slug/{slug}")
    public GenreResponse findBySlug(@Parameter(description = "Уникальный slug жанра") @PathVariable String slug) {
        return genres.findBySlug(slug);
    }

    @Operation(summary = "Проверить, занят ли slug жанра")
    @GetMapping("/slug-exists")
    public boolean slugExists(@Parameter(description = "Проверяемый slug") @RequestParam String slug) {
        return genres.slugExists(slug);
    }

    @Operation(summary = "Жанр по id")
    @GetMapping("/{id}")
    public GenreResponse findById(@PathVariable Long id) {
        return genres.findById(id);
    }

    @Operation(summary = "Создать жанр")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public GenreResponse create(@RequestBody GenreRequest request) {
        return genres.create(request);
    }

    @Operation(summary = "Изменить жанр")
    @PutMapping("/{id}")
    public GenreResponse update(@PathVariable Long id, @RequestBody GenreRequest request) {
        return genres.update(id, request);
    }

    @Operation(summary = "Удалить жанр")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        genres.delete(id);
    }
}
