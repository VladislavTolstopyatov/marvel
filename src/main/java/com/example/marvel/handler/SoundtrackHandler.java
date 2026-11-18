package com.example.marvel.handler;

import com.example.marvel.dto.SoundtrackRequest;
import com.example.marvel.dto.SoundtrackResponse;
import com.example.marvel.service.SoundtrackService;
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

@Tag(name = "Soundtracks", description = "Саундтреки фильмов")
@RestController
@RequiredArgsConstructor
public class SoundtrackHandler {

    private final SoundtrackService soundtracks;

    @Operation(summary = "Все саундтреки, сгруппированные по фильмам")
    @GetMapping("/api/soundtracks")
    public List<SoundtrackResponse> findAll() {
        return soundtracks.findAll();
    }

    @Operation(summary = "Саундтреки фильма")
    @GetMapping("/api/movies/{movieId}/soundtracks")
    public List<SoundtrackResponse> findByMovie(@PathVariable Long movieId) {
        return soundtracks.findByMovie(movieId);
    }

    @Operation(summary = "Саундтрек по id")
    @GetMapping("/api/soundtracks/{id}")
    public SoundtrackResponse findById(@PathVariable Long id) {
        return soundtracks.findById(id);
    }

    @Operation(summary = "Создать саундтрек")
    @PostMapping("/api/soundtracks")
    @ResponseStatus(HttpStatus.CREATED)
    public SoundtrackResponse create(@RequestBody SoundtrackRequest request) {
        return soundtracks.create(request);
    }

    @Operation(summary = "Изменить саундтрек")
    @PutMapping("/api/soundtracks/{id}")
    public SoundtrackResponse update(@PathVariable Long id, @RequestBody SoundtrackRequest request) {
        return soundtracks.update(id, request);
    }

    @Operation(summary = "Удалить саундтрек")
    @DeleteMapping("/api/soundtracks/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        soundtracks.delete(id);
    }
}
