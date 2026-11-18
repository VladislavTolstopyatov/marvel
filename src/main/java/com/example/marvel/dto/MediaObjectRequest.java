package com.example.marvel.dto;

import java.math.BigDecimal;

public record MediaObjectRequest(
        String bucket,
        String objectKey,
        String mimeType,
        Long sizeBytes,
        String checksumSha256,
        Integer widthPx,
        Integer heightPx,
        BigDecimal durationSeconds
) {
}
