package com.example.marvel.service;

import com.example.marvel.dto.MovieRelationRequest;
import com.example.marvel.dto.MovieRelationResponse;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieRelation;
import com.example.marvel.entity.MovieRelationId;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieRelationMapper;
import com.example.marvel.repository.MovieRelationRepository;
import com.example.marvel.repository.MovieRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MovieRelationService {

    private final MovieRelationRepository relations;
    private final MovieRepository movies;
    private final MovieRelationMapper mapper;

    public List<MovieRelationResponse> findByMovie(Long movieId) {
        return relations.findByMovie_Id(movieId).stream().map(mapper::toResponse).toList();
    }

    public MovieRelationResponse find(Long movieId, Long relatedMovieId) {
        return mapper.toResponse(require(movieId, relatedMovieId));
    }

    @Transactional
    public MovieRelationResponse create(MovieRelationRequest request) {
        requireDifferent(request.movieId(), request.relatedMovieId());
        MovieRelation relation = new MovieRelation();
        relation.setMovie(movie(request.movieId()));
        relation.setRelatedMovie(movie(request.relatedMovieId()));
        relation.setRelation(request.relation());
        return mapper.toResponse(relations.save(relation));
    }

    @Transactional
    public MovieRelationResponse update(MovieRelationRequest request) {
        requireDifferent(request.movieId(), request.relatedMovieId());
        MovieRelation relation = require(request.movieId(), request.relatedMovieId());
        relation.setRelation(request.relation());
        return mapper.toResponse(relations.save(relation));
    }

    @Transactional
    public void delete(Long movieId, Long relatedMovieId) {
        require(movieId, relatedMovieId);
        relations.deleteByMovie_IdAndRelatedMovie_Id(movieId, relatedMovieId);
    }

    private void requireDifferent(Long movieId, Long relatedMovieId) {
        if (movieId != null && movieId.equals(relatedMovieId)) {
            throw new IllegalArgumentException("A movie cannot be related to itself");
        }
    }

    private MovieRelation require(Long movieId, Long relatedMovieId) {
        return NotFoundException.require(
                relations.findById(new MovieRelationId(movieId, relatedMovieId)),
                "Movie relation",
                movieId + " -> " + relatedMovieId
        );
    }

    private Movie movie(Long id) {
        return NotFoundException.require(movies.findById(id), "Movie", id);
    }
}
