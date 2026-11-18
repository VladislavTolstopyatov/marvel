package com.example.marvel.handler;

import com.example.marvel.dto.MovieCrewRequest;
import com.example.marvel.dto.MovieCrewResponse;
import com.example.marvel.service.MovieCrewService;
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

@Tag(name = "Crew", description = "Съёмочная группа фильмов")
@RestController
@RequiredArgsConstructor
public class MovieCrewHandler {

    private final MovieCrewService crew;

    @Operation(summary = "Группа фильма по порядку в титрах")
    @GetMapping("/api/movies/{movieId}/crew")
    public List<MovieCrewResponse> findByMovie(@PathVariable Long movieId) {
        return crew.findByMovie(movieId);
    }

    @Operation(summary = "Работы человека в группах")
    @GetMapping("/api/people/{personId}/crew")
    public List<MovieCrewResponse> findByPerson(@PathVariable Long personId) {
        return crew.findByPerson(personId);
    }

    @Operation(summary = "Запись группы по id")
    @GetMapping("/api/crew/{id}")
    public MovieCrewResponse findById(@PathVariable Long id) {
        return crew.findById(id);
    }

    @Operation(summary = "Добавить человека в группу")
    @PostMapping("/api/crew")
    @ResponseStatus(HttpStatus.CREATED)
    public MovieCrewResponse create(@RequestBody MovieCrewRequest request) {
        return crew.create(request);
    }

    @Operation(summary = "Изменить запись группы")
    @PutMapping("/api/crew/{id}")
    public MovieCrewResponse update(@PathVariable Long id, @RequestBody MovieCrewRequest request) {
        return crew.update(id, request);
    }

    @Operation(summary = "Удалить запись группы")
    @DeleteMapping("/api/crew/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        crew.delete(id);
    }
}
