package com.example.marvel.dto;

import com.example.marvel.entity.ProfileImageRole;

public record CharacterImageResponse(
        Long id,
        Long characterId,
        Long mediaObjectId,
        ProfileImageRole role,
        String altText,
        Integer sortOrder,
        boolean primary
) {
}
