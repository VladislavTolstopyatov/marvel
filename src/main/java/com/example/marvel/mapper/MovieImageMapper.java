package com.example.marvel.mapper;

import com.example.marvel.dto.MovieImageResponse;
import com.example.marvel.entity.MovieImage;
import com.example.marvel.entity.MovieImageRole;
import org.springframework.stereotype.Component;

@Component
public class MovieImageMapper {

    public MovieImageResponse toResponse(MovieImage image) {
        return new MovieImageResponse(
                image.getId(),
                image.getMovie() == null ? null : image.getMovie().getId(),
                image.getMediaObject() == null ? null : image.getMediaObject().getId(),
                image.getRole(),
                image.getAltText(),
                image.getSortOrder(),
                image.isPrimary()
        );
    }

    public MovieImageRole roleOrDefault(MovieImageRole role) {
        return role == null ? MovieImageRole.POSTER : role;
    }

    public int sortOrder(Integer sortOrder) {
        return sortOrder == null ? 0 : sortOrder;
    }
}
