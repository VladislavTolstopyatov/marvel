package com.example.marvel.mapper;

import com.example.marvel.dto.GenreRequest;
import com.example.marvel.dto.GenreResponse;
import com.example.marvel.entity.Genre;
import org.springframework.stereotype.Component;

@Component
public class GenreMapper {

    public GenreResponse toResponse(Genre genre) {
        return new GenreResponse(genre.getId(), genre.getSlug(), genre.getName());
    }

    public Genre toEntity(GenreRequest request) {
        Genre genre = new Genre();
        copy(request, genre);
        return genre;
    }

    public void copy(GenreRequest request, Genre genre) {
        genre.setSlug(request.slug());
        genre.setName(request.name());
    }
}
