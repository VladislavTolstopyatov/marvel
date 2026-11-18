package com.example.marvel.mapper;

import com.example.marvel.dto.MovieRequest;
import com.example.marvel.dto.MovieResponse;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieStatus;
import org.springframework.stereotype.Component;

@Component
public class MovieMapper {

    public MovieResponse toResponse(Movie movie) {
        return new MovieResponse(
                movie.getId(),
                movie.getSlug(),
                movie.getTitle(),
                movie.getOriginalTitle(),
                movie.getTagline(),
                movie.getSynopsis(),
                movie.getReleaseDate(),
                movie.getRuntimeMinutes(),
                movie.getStatus(),
                movie.getPhase() == null ? null : movie.getPhase().getId(),
                movie.getTrailerUrl(),
                movie.getChronologyOrder(),
                movie.getCreatedAt(),
                movie.getUpdatedAt()
        );
    }

    public Movie toEntity(MovieRequest request) {
        Movie movie = new Movie();
        copy(request, movie);
        return movie;
    }

    public void copy(MovieRequest request, Movie movie) {
        movie.setSlug(request.slug());
        movie.setTitle(request.title());
        movie.setOriginalTitle(request.originalTitle());
        movie.setTagline(request.tagline());
        movie.setSynopsis(request.synopsis());
        movie.setReleaseDate(request.releaseDate());
        movie.setRuntimeMinutes(request.runtimeMinutes());
        movie.setStatus(request.status() == null ? MovieStatus.ANNOUNCED : request.status());
        movie.setTrailerUrl(request.trailerUrl());
        movie.setChronologyOrder(request.chronologyOrder());
    }
}
