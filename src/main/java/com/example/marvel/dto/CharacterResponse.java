package com.example.marvel.dto;

import java.time.Instant;

public record CharacterResponse(
        Long id,
        String slug,
        String name,
        String realName,
        String biography,
        String species,
        String firstAppearance,
        Instant createdAt,
        Instant updatedAt
) {
}
