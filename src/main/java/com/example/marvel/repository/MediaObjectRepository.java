package com.example.marvel.repository;

import com.example.marvel.entity.MediaObject;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface MediaObjectRepository extends JpaRepository<MediaObject, Long> {

    Optional<MediaObject> findByBucketAndObjectKey(String bucket, String objectKey);
}
