package com.example.marvel.dto;

import com.example.marvel.entity.ProfileImageRole;

public record PersonImageResponse(
        Long id,
        Long personId,
        Long mediaObjectId,
        ProfileImageRole role,
        String altText,
        Integer sortOrder,
        boolean primary
) {
}
