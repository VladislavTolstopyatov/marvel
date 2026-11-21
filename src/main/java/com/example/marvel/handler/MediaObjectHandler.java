package com.example.marvel.handler;

import com.example.marvel.dto.MediaObjectRequest;
import com.example.marvel.dto.MediaObjectResponse;
import com.example.marvel.service.MediaObjectService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.InputStreamResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Tag(name = "Media", description = "Файлы (картинки и аудио) в MinIO: загрузка, раздача, метаданные")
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

    @Operation(summary = "Метаданные файла по id")
    @GetMapping("/{id}")
    public MediaObjectResponse findById(@PathVariable Long id) {
        return media.findById(id);
    }

    @Operation(summary = "Содержимое файла", description = "Байты из MinIO: картинки для <img>, аудио для плеера. Для внешних записей (bucket=external) — 302 на исходный URL")
    @GetMapping("/{id}/content")
    public ResponseEntity<?> content(@PathVariable Long id,
            @RequestHeader(value = HttpHeaders.RANGE, required = false) String range) {
        MediaObjectService.LoadedFile loaded = media.load(id);
        // внешняя запись: в object_key лежит полный URL — браузер сам перейдёт на источник
        if ("external".equals(loaded.meta().getBucket())) {
            return ResponseEntity.status(HttpStatus.FOUND)
                    .location(java.net.URI.create(loaded.meta().getObjectKey()))
                    .build();
        }
        // HTTP Range: перемотка аудио/видео в плеере (206 Partial Content)
        long size = loaded.meta().getSizeBytes() != null ? loaded.meta().getSizeBytes() : 0;
        long[] rangeBounds = range != null && size > 0 ? parseRange(range, size) : null;
        if (rangeBounds != null) {
            long start = rangeBounds[0];
            long end = rangeBounds[1];
            MediaObjectService.LoadedFile part = media.loadRange(id, start, end - start + 1);
            return ResponseEntity.status(HttpStatus.PARTIAL_CONTENT)
                    .contentType(MediaType.parseMediaType(loaded.meta().getMimeType()))
                    .contentLength(end - start + 1)
                    .header(HttpHeaders.CONTENT_RANGE, "bytes " + start + "-" + end + "/" + size)
                    .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                    .header(HttpHeaders.CONTENT_DISPOSITION, "inline")
                    .body(new InputStreamResource(part.content()));
        }
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(loaded.meta().getMimeType()))
                .contentLength(size)
                .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline")
                .body(new InputStreamResource(loaded.content()));
    }

    /**
     * Разбирает заголовок Range (поддержка "bytes=start-end", "bytes=start-",
     * "bytes=-suffix"; несколько диапазонов не нужно — браузеры так аудио не запрашивают).
     * Возвращает {start, end} включительно или null, если заголовок некорректный.
     */
    private long[] parseRange(String range, long size) {
        try {
            String spec = range.trim().toLowerCase();
            if (!spec.startsWith("bytes=")) return null;
            String part = spec.substring("bytes=".length()).split(",")[0].trim();
            int dash = part.indexOf('-');
            if (dash < 0) return null;
            long start;
            long end;
            if (dash == 0) {                       // bytes=-suffix: последние N байт
                long suffix = Long.parseLong(part.substring(1));
                if (suffix <= 0) return null;
                start = Math.max(0, size - suffix);
                end = size - 1;
            } else {
                start = Long.parseLong(part.substring(0, dash));
                String endPart = part.substring(dash + 1);
                end = endPart.isEmpty() ? size - 1 : Long.parseLong(endPart);
                if (end >= size) end = size - 1;
            }
            if (start < 0 || start > end || start >= size) return null;
            return new long[]{start, end};
        } catch (NumberFormatException brokenHeader) {
            return null;
        }
    }

    @Operation(summary = "Локализовать внешнее изображение",
            description = "Скачивает файл по внешнему URL и сохраняет в MinIO. ID не меняется — все ссылки целы")
    @PostMapping("/{id}/localize")
    public MediaObjectResponse localize(@PathVariable Long id) {
        return media.localize(id);
    }

    @Operation(summary = "Загрузить файл в MinIO",
            description = "multipart/form-data с полем file; возвращает метаданные")
    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public MediaObjectResponse upload(@RequestParam("file") org.springframework.web.multipart.MultipartFile file) {
        return media.upload(file);
    }

    @Operation(summary = "Зарегистрировать файл вручную")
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

    @Operation(summary = "Удалить файл", description = "Удаляет объект из MinIO и запись метаданных")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        media.delete(id);
    }
}
