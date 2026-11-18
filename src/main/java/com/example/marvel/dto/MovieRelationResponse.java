package com.example.marvel.dto;

import com.example.marvel.entity.MovieRelationKind;

public record MovieRelationResponse(Long movieId, Long relatedMovieId, MovieRelationKind relation) {
}
