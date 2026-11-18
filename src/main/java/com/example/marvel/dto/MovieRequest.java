package com.example.marvel.dto;

import com.example.marvel.entity.MovieStatus;

import java.time.LocalDate;

public record MovieRequest(
        String slug,
        String title,
        String originalTitle,
        String tagline,
        String synopsis,
        LocalDate releaseDate,
        Integer runtimeMinutes,
        MovieStatus status,
        Long phaseId,
        String trailerUrl,
        Integer chronologyOrder
) {
}
