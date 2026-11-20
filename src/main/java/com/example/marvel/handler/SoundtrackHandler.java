package com.example.marvel.handler;

import com.example.marvel.dto.SoundtrackRequest;
import com.example.marvel.dto.SoundtrackResponse;
import com.example.marvel.service.SoundtrackService;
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

    @Operation(summary = "Создать саундтрек", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательная обложка (file)")
    @PostMapping(value = "/api/soundtracks", consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public SoundtrackResponse createJson(@RequestBody SoundtrackRequest request) {
        return soundtracks.create(request, null);
    }

    @PostMapping(value = "/api/soundtracks", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public SoundtrackResponse createMultipart(
            @RequestPart("request") SoundtrackRequest request,
            @RequestPart(value = "file", required = false) MultipartFile cover
    ) {
        return soundtracks.create(request, cover);
    }

    @Operation(summary = "Изменить саундтрек", description = "JSON без файла либо multipart/form-data: JSON-часть request + необязательная новая обложка (file)")
    @PutMapping(value = "/api/soundtracks/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public SoundtrackResponse updateJson(@PathVariable Long id, @RequestBody SoundtrackRequest request) {
        return soundtracks.update(id, request, null);
    }

    @PutMapping(value = "/api/soundtracks/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public SoundtrackResponse updateMultipart(
            @PathVariable Long id,
            @RequestPart("request") SoundtrackRequest request,
            @RequestPart(value = "file", required = false) MultipartFile cover
    ) {
        return soundtracks.update(id, request, cover);
    }

    @Operation(summary = "Удалить саундтрек")
    @DeleteMapping("/api/soundtracks/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        soundtracks.delete(id);
    }
}
