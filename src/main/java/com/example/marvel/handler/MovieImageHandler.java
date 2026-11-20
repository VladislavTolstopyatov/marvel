package com.example.marvel.handler;

import com.example.marvel.dto.MovieImageRequest;
import com.example.marvel.dto.MovieImageResponse;
import com.example.marvel.entity.MovieImageRole;
import com.example.marvel.service.MovieImageService;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Tag(name = "Movie images", description = "Постеры, задники, кадры и логотипы фильмов")
@RestController
@RequiredArgsConstructor
public class MovieImageHandler {

    private final MovieImageService images;

    @Operation(summary = "Изображения фильма")
    @GetMapping("/api/movies/{movieId}/images")
    public List<MovieImageResponse> findByMovie(@PathVariable Long movieId) {
        return images.findByMovie(movieId);
    }

    @Operation(summary = "Основное изображение фильма выбранной роли")
    @GetMapping("/api/movies/{movieId}/images/primary")
    public MovieImageResponse findPrimary(
            @PathVariable Long movieId,
            @Parameter(description = "POSTER, BACKDROP, STILL или LOGO") @RequestParam MovieImageRole role
    ) {
        return images.findPrimary(movieId, role);
    }

    @Operation(summary = "Изображение фильма по id")
    @GetMapping("/api/movie-images/{id}")
    public MovieImageResponse findById(@PathVariable Long id) {
        return images.findById(id);
    }

    @Operation(summary = "Прикрепить изображение к фильму", description = "JSON (attach существующего mediaObjectId) либо multipart/form-data с файлом (file)")
    @PostMapping(value = "/api/movie-images", consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public MovieImageResponse createJson(@RequestBody MovieImageRequest request) {
        return images.create(request, null);
    }

    @PostMapping(value = "/api/movie-images", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public MovieImageResponse createMultipart(
            @RequestPart("request") MovieImageRequest request,
            @RequestPart(value = "file", required = false) MultipartFile file
    ) {
        return images.create(request, file);
    }

    @Operation(summary = "Изменить изображение фильма", description = "JSON либо multipart/form-data: JSON-часть request + необязательный новый файл (file)")
    @PutMapping(value = "/api/movie-images/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public MovieImageResponse updateJson(@PathVariable Long id, @RequestBody MovieImageRequest request) {
        return images.update(id, request, null);
    }

    @PutMapping(value = "/api/movie-images/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public MovieImageResponse updateMultipart(
            @PathVariable Long id,
            @RequestPart("request") MovieImageRequest request,
            @RequestPart(value = "file", required = false) MultipartFile file
    ) {
        return images.update(id, request, file);
    }

    @Operation(summary = "Открепить изображение фильма")
    @DeleteMapping("/api/movie-images/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        images.delete(id);
    }
}
