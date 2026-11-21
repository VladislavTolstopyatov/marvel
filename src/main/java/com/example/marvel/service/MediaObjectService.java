package com.example.marvel.service;

import com.example.marvel.config.MinioProperties;
import com.example.marvel.dto.MediaObjectRequest;
import com.example.marvel.dto.MediaObjectResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MediaObjectMapper;
import com.example.marvel.repository.MediaObjectRepository;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MediaObjectService {

    private final MediaObjectRepository mediaObjects;
    private final MediaObjectMapper mapper;
    private final MediaStorageService storage;
    private final MinioProperties minioProps;
    private final MinioClient minioClient;

    public List<MediaObjectResponse> findAll() {
        return mediaObjects.findAll().stream().map(mapper::toResponse).toList();
    }

    public MediaObjectResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    public MediaObjectResponse findByBucketAndKey(String bucket, String objectKey) {
        return mapper.toResponse(NotFoundException.require(
                mediaObjects.findByBucketAndObjectKey(bucket, objectKey),
                "Media", bucket + "/" + objectKey
        ));
    }

    @Transactional
    public MediaObjectResponse upload(MultipartFile file) {
        MediaObject media = storage.upload(file);
        return mapper.toResponse(mediaObjects.save(media));
    }

    public LoadedFile load(Long id) {
        MediaObject media = require(id);
        InputStream stream = "external".equals(media.getBucket()) ? null : storage.openStream(media);
        return new LoadedFile(media, stream);
    }

    /** Часть файла для HTTP Range (перемотка аудио в плеере). */
    public LoadedFile loadRange(Long id, long start, long length) {
        MediaObject media = require(id);
        InputStream stream = "external".equals(media.getBucket()) ? null : storage.openRange(media, start, length);
        return new LoadedFile(media, stream);
    }

    public record LoadedFile(MediaObject meta, InputStream content) {}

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

    @Transactional
    public void delete(Long id) {
        MediaObject media = require(id);
        if (!"external".equals(media.getBucket())) {
            storage.delete(media);
        }
        mediaObjects.delete(media);
    }

    /**
     * Скачивает файл по внешнему URL и сохраняет его в MinIO,
     * обновляя существующую запись (ID не меняется — все ссылки целы).
     */
    @Transactional
    public MediaObjectResponse localize(Long id) {
        MediaObject media = require(id);
        if (!"external".equals(media.getBucket())) {
            return mapper.toResponse(media);
        }
        try {
            var request = HttpRequest.newBuilder(URI.create(media.getObjectKey())).GET().build();
            var response = HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofByteArray());
            if (response.statusCode() != 200) {
                throw new IllegalStateException("HTTP " + response.statusCode());
            }
            byte[] buf = response.body();
            if (buf.length < 500) throw new IllegalStateException("file too small");

            String ext = extOf(media.getObjectKey());
            String objectKey = "img-" + media.getId() + ext;
            try (var in = new ByteArrayInputStream(buf)) {
                minioClient.putObject(PutObjectArgs.builder()
                        .bucket(minioProps.bucketName())
                        .object(objectKey)
                        .stream(in, buf.length, -1)
                        .contentType(media.getMimeType())
                        .build());
            }
            media.setBucket(minioProps.bucketName());
            media.setObjectKey(objectKey);
            media.setSizeBytes((long) buf.length);
            mediaObjects.save(media);
            return mapper.toResponse(media);
        } catch (Exception e) {
            if (e instanceof RuntimeException re) throw re;
            throw new IllegalStateException("localize failed: " + e.getMessage(), e);
        }
    }

    private String extOf(String url) {
        String key = url.toLowerCase().split("\\?")[0];
        int dot = key.lastIndexOf('.');
        return dot > 0 ? key.substring(dot) : ".jpg";
    }

    private MediaObject require(Long id) {
        return NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
