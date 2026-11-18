package com.example.marvel.dto;

import com.example.marvel.entity.MovieRelationKind;

public record MovieRelationRequest(Long movieId, Long relatedMovieId, MovieRelationKind relation) {
}
