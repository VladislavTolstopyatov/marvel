package com.example.marvel.service;

import com.example.marvel.dto.MediaObjectRequest;
import com.example.marvel.dto.MediaObjectResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MediaObjectMapper;
import com.example.marvel.repository.MediaObjectRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.InputStream;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MediaObjectService {

    private final MediaObjectRepository mediaObjects;
    private final MediaObjectMapper mapper;
    private final MediaStorageService storage;

    public List<MediaObjectResponse> findAll() {
        return mediaObjects.findAll().stream().map(mapper::toResponse).toList();
    }

    public MediaObjectResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    public MediaObjectResponse findByBucketAndKey(String bucket, String objectKey) {
        return mapper.toResponse(NotFoundException.require(
                mediaObjects.findByBucketAndObjectKey(bucket, objectKey),
                "Media",
                bucket + "/" + objectKey
        ));
    }

    /** Загружает файл в MinIO и сохраняет метаданные. */
    @Transactional
    public MediaObjectResponse upload(MultipartFile file) {
        MediaObject media = storage.upload(file);
        return mapper.toResponse(mediaObjects.save(media));
    }

    /** Открывает поток байтов файла из MinIO. Для внешних записей поток не нужен — хендлер отдаёт 302. */
    public LoadedFile load(Long id) {
        MediaObject media = require(id);
        InputStream stream = "external".equals(media.getBucket()) ? null : storage.openStream(media);
        return new LoadedFile(media, stream);
    }

    public record LoadedFile(MediaObject meta, InputStream content) {
    }

    @Transactional
    public MediaObjectResponse create(MediaObjectRequest request) {
        if (mediaObjects.findByBucketAndObjectKey(request.bucket(), request.objectKey()).isPresent()) {
            throw new ConflictException("Media already exists: " + request.bucket() + "/" + request.objectKey());
        }
        return mapper.toResponse(mediaObjects.save(mapper.toEntity(request)));
    }

    @Transactional
    public MediaObjectResponse update(Long id, MediaObjectRequest request) {
        MediaObject media = require(id);
        mediaObjects.findByBucketAndObjectKey(request.bucket(), request.objectKey())
                .filter(existing -> !existing.getId().equals(id))
                .ifPresent(existing -> {
                    throw new ConflictException("Media already exists: " + request.bucket() + "/" + request.objectKey());
                });
        mapper.copy(request, media);
        return mapper.toResponse(mediaObjects.save(media));
    }

    /** Удаляет объект из MinIO (кроме внешних записей) и запись метаданных. */
    @Transactional
    public void delete(Long id) {
        MediaObject media = require(id);
        if (!"external".equals(media.getBucket())) {
            storage.delete(media);
        }
        mediaObjects.delete(media);
    }

    private MediaObject require(Long id) {
        return NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
