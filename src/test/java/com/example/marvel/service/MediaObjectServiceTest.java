package com.example.marvel.service;

import com.example.marvel.dto.MediaObjectRequest;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MediaObjectMapper;
import com.example.marvel.config.MinioProperties;
import com.example.marvel.repository.MediaObjectRepository;
import io.minio.MinioClient;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MediaObjectServiceTest {

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private MediaStorageService storage;

    @Mock
    private MinioProperties minioProps;

    @Mock
    private MinioClient minioClient;

    private MediaObjectService service;

    @BeforeEach
    void setUp() {
        service = new MediaObjectService(mediaObjects, new MediaObjectMapper(), storage, minioProps, minioClient);
    }

    @Test
    void findsByBucketAndKey() {
        when(mediaObjects.findByBucketAndObjectKey("posters", "iron-man.webp"))
                .thenReturn(Optional.of(media(1L, "posters", "iron-man.webp")));

        assertEquals(1L, service.findByBucketAndKey("posters", "iron-man.webp").id());
    }

    @Test
    void rejectsDuplicateKeyOnCreate() {
        when(mediaObjects.findByBucketAndObjectKey("posters", "iron-man.webp"))
                .thenReturn(Optional.of(media(1L, "posters", "iron-man.webp")));

        assertThrows(ConflictException.class, () -> service.create(request("posters", "iron-man.webp")));
    }

    @Test
    void allowsUpdateOfOwnKeyAndRejectsAnotherRecord() {
        MediaObject current = media(1L, "posters", "iron-man.webp");
        MediaObject other = media(2L, "posters", "thor.webp");
        when(mediaObjects.findById(1L)).thenReturn(Optional.of(current));
        when(mediaObjects.findByBucketAndObjectKey("posters", "iron-man.webp")).thenReturn(Optional.of(current));
        when(mediaObjects.save(any(MediaObject.class))).thenAnswer(invocation -> invocation.getArgument(0));

        assertEquals("image/webp", service.update(1L, request("posters", "iron-man.webp")).mimeType());

        when(mediaObjects.findByBucketAndObjectKey("posters", "thor.webp")).thenReturn(Optional.of(other));
        assertThrows(ConflictException.class, () -> service.update(1L, request("posters", "thor.webp")));
    }

    @Test
    void reportsMissingMedia() {
        when(mediaObjects.findById(9L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.findById(9L));
    }

    private MediaObjectRequest request(String bucket, String key) {
        return new MediaObjectRequest(bucket, key, "image/webp", 10L, null, null, null, null);
    }

    private MediaObject media(Long id, String bucket, String key) {
        MediaObject media = new MediaObject();
        media.setId(id);
        media.setBucket(bucket);
        media.setObjectKey(key);
        media.setMimeType("image/webp");
        media.setSizeBytes(10L);
        return media;
    }
}
