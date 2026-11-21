package com.example.marvel.service;

import com.example.marvel.config.MinioProperties;
import com.example.marvel.entity.MediaObject;
import io.minio.BucketExistsArgs;
import io.minio.GetObjectArgs;
import io.minio.GetObjectResponse;
import io.minio.MakeBucketArgs;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.RemoveObjectArgs;
import io.minio.errors.ErrorResponseException;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.io.InputStream;
import java.util.Locale;
import java.util.UUID;

/**
 * Реальное хранение байтов в S3-совместимом MinIO: загрузка, чтение и удаление объектов.
 * Метаданные при этом лежат в таблице media_objects.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class MediaStorageService {

    private final MinioClient minio;
    private final MinioProperties props;

    /** Создаёт бакет при старте, если его ещё нет. MinIO недоступен — не мешаем старту приложения. */
    @PostConstruct
    void ensureBucket() {
        try {
            if (!minio.bucketExists(BucketExistsArgs.builder().bucket(props.bucketName()).build())) {
                minio.makeBucket(MakeBucketArgs.builder().bucket(props.bucketName()).build());
            }
        } catch (Exception exception) {
            log.warn("MinIO is not available yet, bucket will be created on first upload: {}", exception.getMessage());
        }
    }

    /** Загружает файл в MinIO и возвращает несохранённую сущность с метаданными. */
    public MediaObject upload(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("File is required");
        }
        String mimeType = file.getContentType() != null ? file.getContentType() : "application/octet-stream";
        String objectKey = UUID.randomUUID() + extension(file.getOriginalFilename());
        try (InputStream in = file.getInputStream()) {
            minio.putObject(PutObjectArgs.builder()
                    .bucket(props.bucketName())
                    .object(objectKey)
                    .stream(in, file.getSize(), -1)
                    .contentType(mimeType)
                    .build());
        } catch (Exception exception) {
            throw new IllegalStateException("Failed to store file in MinIO: " + exception.getMessage(), exception);
        }
        MediaObject media = new MediaObject();
        media.setBucket(props.bucketName());
        media.setObjectKey(objectKey);
        media.setMimeType(mimeType);
        media.setSizeBytes(file.getSize());
        if (mimeType.toLowerCase(Locale.ROOT).startsWith("image/")) {
            applyImageDimensions(file, media);
        }
        return media;
    }

    /** Открывает поток байтов объекта из MinIO. */
    public GetObjectResponse openStream(MediaObject media) {
        try {
            return minio.getObject(GetObjectArgs.builder()
                    .bucket(media.getBucket())
                    .object(media.getObjectKey())
                    .build());
        } catch (ErrorResponseException notFound) {
            throw new com.example.marvel.exception.NotFoundException(
                    "File not found in storage: " + media.getBucket() + "/" + media.getObjectKey());
        } catch (Exception exception) {
            throw new IllegalStateException("Failed to read file from MinIO: " + exception.getMessage(), exception);
        }
    }

    /** Открывает поток части объекта (HTTP Range) — нужна перемотке аудио в плеере. */
    public GetObjectResponse openRange(MediaObject media, long start, long length) {
        try {
            return minio.getObject(GetObjectArgs.builder()
                    .bucket(media.getBucket())
                    .object(media.getObjectKey())
                    .offset(start)
                    .length(length)
                    .build());
        } catch (ErrorResponseException notFound) {
            throw new com.example.marvel.exception.NotFoundException(
                    "File not found in storage: " + media.getBucket() + "/" + media.getObjectKey());
        } catch (Exception exception) {
            throw new IllegalStateException("Failed to read file range from MinIO: " + exception.getMessage(), exception);
        }
    }

    /** Удаляет объект из MinIO. Отсутствие объекта не считается ошибкой. */
    public void delete(MediaObject media) {
        try {
            minio.removeObject(RemoveObjectArgs.builder()
                    .bucket(media.getBucket())
                    .object(media.getObjectKey())
                    .build());
        } catch (ErrorResponseException notFound) {
            // объект уже удалён — это нормально
        } catch (Exception exception) {
            throw new IllegalStateException("Failed to delete file from MinIO: " + exception.getMessage(), exception);
        }
    }

    private void applyImageDimensions(MultipartFile file, MediaObject media) {
        try (InputStream in = file.getInputStream()) {
            var image = ImageIO.read(in);
            if (image != null) {
                media.setWidthPx(image.getWidth());
                media.setHeightPx(image.getHeight());
            }
        } catch (Exception exception) {
            // размеры не критичны, оставляем null
        }
    }

    private String extension(String originalFilename) {
        if (originalFilename == null) {
            return "";
        }
        int dot = originalFilename.lastIndexOf('.');
        if (dot < 0 || dot == originalFilename.length() - 1) {
            return "";
        }
        return originalFilename.substring(dot).toLowerCase(Locale.ROOT);
    }
}
