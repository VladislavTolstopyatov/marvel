package com.example.marvel.mapper;

import com.example.marvel.dto.MovieCrewResponse;
import com.example.marvel.entity.MovieCrew;
import org.springframework.stereotype.Component;

@Component
public class MovieCrewMapper {

    public MovieCrewResponse toResponse(MovieCrew crew) {
        return new MovieCrewResponse(
                crew.getId(),
                crew.getMovie() == null ? null : crew.getMovie().getId(),
                crew.getPerson() == null ? null : crew.getPerson().getId(),
                crew.getCrewRole() == null ? null : crew.getCrewRole().getId(),
                crew.getCreditOrder()
        );
    }
}
