package com.example.marvel.handler;

import com.example.marvel.dto.MovieRequest;
import com.example.marvel.dto.MovieResponse;
import com.example.marvel.service.MovieService;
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

@Tag(name = "Movies", description = "Фильмы: дата выхода, хронология вселенной и карточка по slug")
@RestController
@RequestMapping("/api/movies")
@RequiredArgsConstructor
public class MovieHandler {

    private final MovieService movies;

    @Operation(summary = "Список фильмов по дате выхода")
    @GetMapping
    public List<MovieResponse> findByReleaseDate() {
        return movies.findByReleaseDate();
    }

    @Operation(summary = "Список фильмов по хронологии вселенной")
    @GetMapping("/chronology")
    public List<MovieResponse> findByChronology() {
        return movies.findByChronology();
    }

    @Operation(summary = "Фильм по slug")
    @GetMapping("/by-slug/{slug}")
    public MovieResponse findBySlug(@Parameter(description = "Уникальный slug фильма") @PathVariable String slug) {
        return movies.findBySlug(slug);
    }

    @Operation(summary = "Проверить, занят ли slug фильма")
    @GetMapping("/slug-exists")
    public boolean slugExists(@Parameter(description = "Проверяемый slug") @RequestParam String slug) {
        return movies.slugExists(slug);
    }

    @Operation(summary = "Фильм по id")
    @GetMapping("/{id}")
    public MovieResponse findById(@PathVariable Long id) {
        return movies.findById(id);
    }

    @Operation(summary = "Создать фильм", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательный файл-постер (file)")
    @PostMapping(consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public MovieResponse createJson(@RequestBody MovieRequest request) {
        return movies.create(request, null);
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public MovieResponse createMultipart(
            @RequestPart("request") MovieRequest request,
            @RequestPart(value = "file", required = false) MultipartFile poster
    ) {
        return movies.create(request, poster);
    }

    @Operation(summary = "Изменить фильм", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательный новый постер (file)")
    @PutMapping(value = "/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public MovieResponse updateJson(@PathVariable Long id, @RequestBody MovieRequest request) {
        return movies.update(id, request, null);
    }

    @PutMapping(value = "/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public MovieResponse updateMultipart(
            @PathVariable Long id,
            @RequestPart("request") MovieRequest request,
            @RequestPart(value = "file", required = false) MultipartFile poster
    ) {
        return movies.update(id, request, poster);
    }

    @Operation(summary = "Удалить фильм")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        movies.delete(id);
    }
}
