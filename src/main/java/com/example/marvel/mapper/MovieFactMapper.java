package com.example.marvel.mapper;

import com.example.marvel.dto.MovieFactResponse;
import com.example.marvel.entity.MovieFact;
import org.springframework.stereotype.Component;

@Component
public class MovieFactMapper {

    public MovieFactResponse toResponse(MovieFact fact) {
        return new MovieFactResponse(
                fact.getId(),
                fact.getMovie() == null ? null : fact.getMovie().getId(),
                fact.getBody(),
                fact.getSortOrder()
        );
    }

    public int sortOrder(Integer sortOrder) {
        return sortOrder == null ? 0 : sortOrder;
    }
}
