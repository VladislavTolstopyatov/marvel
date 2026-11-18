package com.example.marvel.handler;

import com.example.marvel.dto.MediaObjectRequest;
import com.example.marvel.dto.MediaObjectResponse;
import com.example.marvel.service.MediaObjectService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "Media", description = "Метаданные файлов в хранилище. Сами байты лежат вне базы")
@RestController
@RequestMapping("/api/media")
@RequiredArgsConstructor
public class MediaObjectHandler {

    private final MediaObjectService media;

    @Operation(summary = "Список файлов")
    @GetMapping
    public List<MediaObjectResponse> findAll() {
        return media.findAll();
    }

    @Operation(summary = "Файл по бакету и ключу")
    @GetMapping("/by-key")
    public MediaObjectResponse findByBucketAndKey(
            @Parameter(description = "Имя бакета") @RequestParam String bucket,
            @Parameter(description = "Ключ объекта") @RequestParam String objectKey
    ) {
        return media.findByBucketAndKey(bucket, objectKey);
    }

    @Operation(summary = "Файл по id")
    @GetMapping("/{id}")
    public MediaObjectResponse findById(@PathVariable Long id) {
        return media.findById(id);
    }

    @Operation(summary = "Зарегистрировать файл")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public MediaObjectResponse create(@RequestBody MediaObjectRequest request) {
        return media.create(request);
    }

    @Operation(summary = "Изменить метаданные файла")
    @PutMapping("/{id}")
    public MediaObjectResponse update(@PathVariable Long id, @RequestBody MediaObjectRequest request) {
        return media.update(id, request);
    }

    @Operation(summary = "Удалить метаданные файла")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        media.delete(id);
    }
}
