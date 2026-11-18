package com.example.marvel.dto;

import com.example.marvel.entity.MovieImageRole;

public record MovieImageResponse(
        Long id,
        Long movieId,
        Long mediaObjectId,
        MovieImageRole role,
        String altText,
        Integer sortOrder,
        boolean primary
) {
}
