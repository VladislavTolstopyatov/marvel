package com.example.marvel.dto;

import java.time.Instant;
import java.time.LocalDate;

public record PersonResponse(
        Long id,
        String slug,
        String fullName,
        String biography,
        LocalDate birthDate,
        LocalDate deathDate,
        String birthPlace,
        Instant createdAt,
        Instant updatedAt
) {
}
