package com.example.marvel.dto;

import java.math.BigDecimal;
import java.time.Instant;

public record MediaObjectResponse(
        Long id,
        String bucket,
        String objectKey,
        String mimeType,
        Long sizeBytes,
        String checksumSha256,
        Integer widthPx,
        Integer heightPx,
        BigDecimal durationSeconds,
        Instant createdAt
) {
}
