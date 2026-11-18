package com.example.marvel.dto;

import java.math.BigDecimal;

public record TrackRequest(
        Long soundtrackId,
        String title,
        Integer trackNumber,
        BigDecimal durationSeconds,
        String artistName,
        Long audioMediaId
) {
}
