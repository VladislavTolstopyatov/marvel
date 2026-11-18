package com.example.marvel.mapper;

import com.example.marvel.dto.MediaObjectRequest;
import com.example.marvel.dto.MediaObjectResponse;
import com.example.marvel.entity.MediaObject;
import org.springframework.stereotype.Component;

@Component
public class MediaObjectMapper {

    public MediaObjectResponse toResponse(MediaObject media) {
        return new MediaObjectResponse(
                media.getId(),
                media.getBucket(),
                media.getObjectKey(),
                media.getMimeType(),
                media.getSizeBytes(),
                media.getChecksumSha256(),
                media.getWidthPx(),
                media.getHeightPx(),
                media.getDurationSeconds(),
                media.getCreatedAt()
        );
    }

    public MediaObject toEntity(MediaObjectRequest request) {
        MediaObject media = new MediaObject();
        copy(request, media);
        return media;
    }

    public void copy(MediaObjectRequest request, MediaObject media) {
        media.setBucket(request.bucket());
        media.setObjectKey(request.objectKey());
        media.setMimeType(request.mimeType());
        media.setSizeBytes(request.sizeBytes());
        media.setChecksumSha256(request.checksumSha256());
        media.setWidthPx(request.widthPx());
        media.setHeightPx(request.heightPx());
        media.setDurationSeconds(request.durationSeconds());
    }
}
