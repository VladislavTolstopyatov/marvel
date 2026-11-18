package com.example.marvel.handler;

import com.example.marvel.dto.TrackRequest;
import com.example.marvel.dto.TrackResponse;
import com.example.marvel.service.TrackService;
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

@Tag(name = "Tracks", description = "Треки саундтреков")
@RestController
@RequiredArgsConstructor
public class TrackHandler {

    private final TrackService tracks;

    @Operation(summary = "Треки саундтрека по номеру")
    @GetMapping("/api/soundtracks/{soundtrackId}/tracks")
    public List<TrackResponse> findBySoundtrack(@PathVariable Long soundtrackId) {
        return tracks.findBySoundtrack(soundtrackId);
    }

    @Operation(summary = "Трек по id")
    @GetMapping("/api/tracks/{id}")
    public TrackResponse findById(@PathVariable Long id) {
        return tracks.findById(id);
    }

    @Operation(summary = "Добавить трек")
    @PostMapping("/api/tracks")
    @ResponseStatus(HttpStatus.CREATED)
    public TrackResponse create(@RequestBody TrackRequest request) {
        return tracks.create(request);
    }

    @Operation(summary = "Изменить трек")
    @PutMapping("/api/tracks/{id}")
    public TrackResponse update(@PathVariable Long id, @RequestBody TrackRequest request) {
        return tracks.update(id, request);
    }

    @Operation(summary = "Удалить трек")
    @DeleteMapping("/api/tracks/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        tracks.delete(id);
    }
}
