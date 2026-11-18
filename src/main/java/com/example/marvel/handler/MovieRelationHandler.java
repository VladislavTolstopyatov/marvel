package com.example.marvel.handler;

import com.example.marvel.dto.MovieRelationRequest;
import com.example.marvel.dto.MovieRelationResponse;
import com.example.marvel.service.MovieRelationService;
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

@Tag(name = "Movie relations", description = "Сиквелы, приквелы и спин-оффы. Ключ — пара фильмов")
@RestController
@RequiredArgsConstructor
public class MovieRelationHandler {

    private final MovieRelationService relations;

    @Operation(summary = "Связи фильма")
    @GetMapping("/api/movies/{movieId}/relations")
    public List<MovieRelationResponse> findByMovie(@PathVariable Long movieId) {
        return relations.findByMovie(movieId);
    }

    @Operation(summary = "Связь двух фильмов")
    @GetMapping("/api/movies/{movieId}/relations/{relatedMovieId}")
    public MovieRelationResponse find(
            @PathVariable Long movieId,
            @PathVariable Long relatedMovieId
    ) {
        return relations.find(movieId, relatedMovieId);
    }

    @Operation(summary = "Создать связь фильмов")
    @PostMapping("/api/movie-relations")
    @ResponseStatus(HttpStatus.CREATED)
    public MovieRelationResponse create(@RequestBody MovieRelationRequest request) {
        return relations.create(request);
    }

    @Operation(summary = "Изменить вид связи", description = "Оба id фильмов передаются в теле")
    @PutMapping("/api/movie-relations")
    public MovieRelationResponse update(@RequestBody MovieRelationRequest request) {
        return relations.update(request);
    }

    @Operation(summary = "Удалить связь фильмов")
    @DeleteMapping("/api/movies/{movieId}/relations/{relatedMovieId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long movieId, @PathVariable Long relatedMovieId) {
        relations.delete(movieId, relatedMovieId);
    }
}
