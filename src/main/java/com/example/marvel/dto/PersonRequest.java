package com.example.marvel.dto;

import java.time.Instant;
import java.time.LocalDate;

public record PersonRequest(
        String slug,
        String fullName,
        String biography,
        LocalDate birthDate,
        LocalDate deathDate,
        String birthPlace
) {
}
