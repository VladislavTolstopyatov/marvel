package com.example.marvel.dto;

import java.time.Instant;
import java.time.LocalDate;

public record SoundtrackResponse(
        Long id,
        Long movieId,
        String title,
        Long composerId,
        LocalDate releaseDate,
        Long coverMediaId,
        Instant createdAt
) {
}
