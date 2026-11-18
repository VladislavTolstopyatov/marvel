package com.example.marvel.handler;

import com.example.marvel.dto.MovieFactRequest;
import com.example.marvel.dto.MovieFactResponse;
import com.example.marvel.service.MovieFactService;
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

@Tag(name = "Movie facts", description = "Факты о съёмках фильма")
@RestController
@RequiredArgsConstructor
public class MovieFactHandler {

    private final MovieFactService facts;

    @Operation(summary = "Все факты, сгруппированные по фильмам")
    @GetMapping("/api/movie-facts")
    public List<MovieFactResponse> findAll() {
        return facts.findAll();
    }

    @Operation(summary = "Факты фильма по порядку")
    @GetMapping("/api/movies/{movieId}/facts")
    public List<MovieFactResponse> findByMovie(@PathVariable Long movieId) {
        return facts.findByMovie(movieId);
    }

    @Operation(summary = "Факт по id")
    @GetMapping("/api/movie-facts/{id}")
    public MovieFactResponse findById(@PathVariable Long id) {
        return facts.findById(id);
    }

    @Operation(summary = "Добавить факт")
    @PostMapping("/api/movie-facts")
    @ResponseStatus(HttpStatus.CREATED)
    public MovieFactResponse create(@RequestBody MovieFactRequest request) {
        return facts.create(request);
    }

    @Operation(summary = "Изменить факт")
    @PutMapping("/api/movie-facts/{id}")
    public MovieFactResponse update(@PathVariable Long id, @RequestBody MovieFactRequest request) {
        return facts.update(id, request);
    }

    @Operation(summary = "Удалить факт")
    @DeleteMapping("/api/movie-facts/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        facts.delete(id);
    }
}
