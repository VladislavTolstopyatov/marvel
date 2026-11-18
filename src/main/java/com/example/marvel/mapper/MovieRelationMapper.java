package com.example.marvel.mapper;

import com.example.marvel.dto.MovieRelationResponse;
import com.example.marvel.entity.MovieRelation;
import org.springframework.stereotype.Component;

@Component
public class MovieRelationMapper {

    public MovieRelationResponse toResponse(MovieRelation relation) {
        return new MovieRelationResponse(
                relation.getMovie() == null ? null : relation.getMovie().getId(),
                relation.getRelatedMovie() == null ? null : relation.getRelatedMovie().getId(),
                relation.getRelation()
        );
    }
}
