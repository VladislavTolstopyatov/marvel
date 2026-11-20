package com.example.marvel.handler;

import com.example.marvel.dto.TrackRequest;
import com.example.marvel.dto.TrackResponse;
import com.example.marvel.service.TrackService;
import io.swagger.v3.oas.annotations.Operation;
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
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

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

    @Operation(summary = "Добавить трек", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательное аудио (file)")
    @PostMapping(value = "/api/tracks", consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public TrackResponse createJson(@RequestBody TrackRequest request) {
        return tracks.create(request, null);
    }

    @PostMapping(value = "/api/tracks", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public TrackResponse createMultipart(
            @RequestPart("request") TrackRequest request,
            @RequestPart(value = "file", required = false) MultipartFile audio
    ) {
        return tracks.create(request, audio);
    }

    @Operation(summary = "Изменить трек", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательное новое аудио (file)")
    @PutMapping(value = "/api/tracks/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public TrackResponse updateJson(@PathVariable Long id, @RequestBody TrackRequest request) {
        return tracks.update(id, request, null);
    }

    @PutMapping(value = "/api/tracks/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public TrackResponse updateMultipart(
            @PathVariable Long id,
            @RequestPart("request") TrackRequest request,
            @RequestPart(value = "file", required = false) MultipartFile audio
    ) {
        return tracks.update(id, request, audio);
    }

    @Operation(summary = "Удалить трек")
    @DeleteMapping("/api/tracks/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        tracks.delete(id);
    }
}
