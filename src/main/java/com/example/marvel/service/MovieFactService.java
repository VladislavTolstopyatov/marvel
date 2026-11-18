package com.example.marvel.service;

import com.example.marvel.dto.MovieFactRequest;
import com.example.marvel.dto.MovieFactResponse;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieFact;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieFactMapper;
import com.example.marvel.repository.MovieFactRepository;
import com.example.marvel.repository.MovieRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MovieFactService {

    private final MovieFactRepository facts;
    private final MovieRepository movies;
    private final MovieFactMapper mapper;

    public List<MovieFactResponse> findByMovie(Long movieId) {
        return facts.findByMovieIdOrderBySortOrderAsc(movieId).stream().map(mapper::toResponse).toList();
    }

    public List<MovieFactResponse> findAll() {
        return facts.findAllByOrderByMovieIdAscSortOrderAsc().stream().map(mapper::toResponse).toList();
    }

    public MovieFactResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public MovieFactResponse create(MovieFactRequest request) {
        return mapper.toResponse(facts.save(apply(request, new MovieFact())));
    }

    @Transactional
    public MovieFactResponse update(Long id, MovieFactRequest request) {
        return mapper.toResponse(facts.save(apply(request, require(id))));
    }

    @Transactional
    public void delete(Long id) {
        facts.delete(require(id));
    }

    private MovieFact apply(MovieFactRequest request, MovieFact fact) {
        fact.setMovie(movie(request.movieId()));
        fact.setBody(request.body());
        fact.setSortOrder(mapper.sortOrder(request.sortOrder()));
        return fact;
    }

    private MovieFact require(Long id) {
        return NotFoundException.require(facts.findById(id), "Fact", id);
    }

    private Movie movie(Long id) {
        return NotFoundException.require(movies.findById(id), "Movie", id);
    }
}
