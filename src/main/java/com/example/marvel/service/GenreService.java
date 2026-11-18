package com.example.marvel.service;

import com.example.marvel.dto.GenreRequest;
import com.example.marvel.dto.GenreResponse;
import com.example.marvel.entity.Genre;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.GenreMapper;
import com.example.marvel.repository.GenreRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class GenreService {

    private final GenreRepository genres;
    private final GenreMapper mapper;

    public List<GenreResponse> findAll() {
        return genres.findAllByOrderByNameAsc().stream().map(mapper::toResponse).toList();
    }

    public GenreResponse findBySlug(String slug) {
        return mapper.toResponse(NotFoundException.require(genres.findBySlug(slug), "Genre", slug));
    }

    public boolean slugExists(String slug) {
        return genres.existsBySlug(slug);
    }

    public GenreResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public GenreResponse create(GenreRequest request) {
        if (genres.existsBySlug(request.slug())) {
            throw new ConflictException("Genre slug already exists: " + request.slug());
        }
        return mapper.toResponse(genres.save(mapper.toEntity(request)));
    }

    @Transactional
    public GenreResponse update(Long id, GenreRequest request) {
        Genre genre = require(id);
        if (!genre.getSlug().equals(request.slug()) && genres.existsBySlug(request.slug())) {
            throw new ConflictException("Genre slug already exists: " + request.slug());
        }
        mapper.copy(request, genre);
        return mapper.toResponse(genres.save(genre));
    }

    @Transactional
    public void delete(Long id) {
        genres.delete(require(id));
    }

    private Genre require(Long id) {
        return NotFoundException.require(genres.findById(id), "Genre", id);
    }
}
