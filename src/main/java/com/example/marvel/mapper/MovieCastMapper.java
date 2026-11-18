package com.example.marvel.mapper;

import com.example.marvel.dto.MovieCastResponse;
import com.example.marvel.entity.MovieCast;
import org.springframework.stereotype.Component;

@Component
public class MovieCastMapper {

    public MovieCastResponse toResponse(MovieCast cast) {
        return new MovieCastResponse(
                cast.getId(),
                cast.getMovie() == null ? null : cast.getMovie().getId(),
                cast.getPerson() == null ? null : cast.getPerson().getId(),
                cast.getCharacter() == null ? null : cast.getCharacter().getId(),
                cast.getBillingOrder()
        );
    }
}
