package com.example.marvel.service;

import com.example.marvel.dto.MovieRequest;
import com.example.marvel.dto.MovieResponse;
import com.example.marvel.entity.McuPhase;
import com.example.marvel.entity.Movie;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieMapper;
import com.example.marvel.repository.McuPhaseRepository;
import com.example.marvel.repository.MovieRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MovieService {

    private final MovieRepository movies;
    private final McuPhaseRepository phases;
    private final MovieMapper mapper;

    public List<MovieResponse> findByReleaseDate() {
        return map(movies.findAllByOrderByReleaseDateAscTitleAsc());
    }

    public List<MovieResponse> findByChronology() {
        return map(movies.findAllByOrderByChronologyOrderAscTitleAsc());
    }

    public MovieResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    public MovieResponse findBySlug(String slug) {
        return mapper.toResponse(NotFoundException.require(movies.findBySlug(slug), "Movie", slug));
    }

    public boolean slugExists(String slug) {
        return movies.existsBySlug(slug);
    }

    @Transactional
    public MovieResponse create(MovieRequest request) {
        if (movies.existsBySlug(request.slug())) {
            throw new ConflictException("Movie slug already exists: " + request.slug());
        }
        Movie movie = mapper.toEntity(request);
        movie.setPhase(phase(request.phaseId()));
        return mapper.toResponse(movies.save(movie));
    }

    @Transactional
    public MovieResponse update(Long id, MovieRequest request) {
        Movie movie = require(id);
        if (!movie.getSlug().equals(request.slug()) && movies.existsBySlug(request.slug())) {
            throw new ConflictException("Movie slug already exists: " + request.slug());
        }
        mapper.copy(request, movie);
        movie.setPhase(phase(request.phaseId()));
        return mapper.toResponse(movies.save(movie));
    }

    @Transactional
    public void delete(Long id) {
        movies.delete(require(id));
    }

    private Movie require(Long id) {
        return NotFoundException.require(movies.findById(id), "Movie", id);
    }

    private McuPhase phase(Long id) {
        if (id == null) {
            return null;
        }
        return NotFoundException.require(phases.findById(id), "Phase", id);
    }

    private List<MovieResponse> map(List<Movie> found) {
        return found.stream().map(mapper::toResponse).toList();
    }
}
