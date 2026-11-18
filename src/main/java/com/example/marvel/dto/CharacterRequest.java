package com.example.marvel.dto;

import java.time.Instant;

public record CharacterRequest(
        String slug,
        String name,
        String realName,
        String biography,
        String species,
        String firstAppearance
) {
}
