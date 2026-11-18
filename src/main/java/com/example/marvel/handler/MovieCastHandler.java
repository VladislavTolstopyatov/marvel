package com.example.marvel.handler;

import com.example.marvel.dto.MovieCastRequest;
import com.example.marvel.dto.MovieCastResponse;
import com.example.marvel.service.MovieCastService;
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

@Tag(name = "Cast", description = "Актёрский состав фильмов")
@RestController
@RequiredArgsConstructor
public class MovieCastHandler {

    private final MovieCastService cast;

    @Operation(summary = "Состав фильма по порядку в титрах")
    @GetMapping("/api/movies/{movieId}/cast")
    public List<MovieCastResponse> findByMovie(@PathVariable Long movieId) {
        return cast.findByMovie(movieId);
    }

    @Operation(summary = "Роли человека")
    @GetMapping("/api/people/{personId}/cast")
    public List<MovieCastResponse> findByPerson(@PathVariable Long personId) {
        return cast.findByPerson(personId);
    }

    @Operation(summary = "Появления персонажа")
    @GetMapping("/api/characters/{characterId}/cast")
    public List<MovieCastResponse> findByCharacter(@PathVariable Long characterId) {
        return cast.findByCharacter(characterId);
    }

    @Operation(summary = "Запись состава по id")
    @GetMapping("/api/cast/{id}")
    public MovieCastResponse findById(@PathVariable Long id) {
        return cast.findById(id);
    }

    @Operation(summary = "Добавить запись в состав", description = "Нужен человек или персонаж")
    @PostMapping("/api/cast")
    @ResponseStatus(HttpStatus.CREATED)
    public MovieCastResponse create(@RequestBody MovieCastRequest request) {
        return cast.create(request);
    }

    @Operation(summary = "Изменить запись состава")
    @PutMapping("/api/cast/{id}")
    public MovieCastResponse update(@PathVariable Long id, @RequestBody MovieCastRequest request) {
        return cast.update(id, request);
    }

    @Operation(summary = "Удалить запись состава")
    @DeleteMapping("/api/cast/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        cast.delete(id);
    }
}
