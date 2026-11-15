package com.example.marvel.repository;

import com.example.marvel.entity.MediaObject;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class MediaObjectRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MediaObjectRepository mediaObjects;

    @Test
    void findsObjectByBucketAndKey() {
        mediaObjects.save(CatalogFixtures.media("movies/1/poster/cover.webp", "image/webp"));

        assertThat(mediaObjects.findByBucketAndObjectKey("marvel-media", "movies/1/poster/cover.webp")).isPresent();
    }

    @Test
    void adminCanDeleteMediaObject() {
        MediaObject media = mediaObjects.save(CatalogFixtures.media("people/1/portrait.webp", "image/webp"));

        mediaObjects.deleteById(media.getId());

        assertThat(mediaObjects.findByBucketAndObjectKey("marvel-media", "people/1/portrait.webp")).isEmpty();
    }
}
