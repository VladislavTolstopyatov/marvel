package com.example.marvel.service;

import com.example.marvel.dto.SoundtrackRequest;
import com.example.marvel.dto.SoundtrackResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.Person;
import com.example.marvel.entity.Soundtrack;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.SoundtrackMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.MovieRepository;
import com.example.marvel.repository.PersonRepository;
import com.example.marvel.repository.SoundtrackRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SoundtrackService {

    private final SoundtrackRepository soundtracks;
    private final MovieRepository movies;
    private final PersonRepository people;
    private final MediaObjectRepository mediaObjects;
    private final SoundtrackMapper mapper;

    public List<SoundtrackResponse> findByMovie(Long movieId) {
        return soundtracks.findByMovieIdOrderByTitleAsc(movieId).stream().map(mapper::toResponse).toList();
    }

    public List<SoundtrackResponse> findAll() {
        return soundtracks.findAllByOrderByMovieIdAscTitleAsc().stream().map(mapper::toResponse).toList();
    }

    public SoundtrackResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public SoundtrackResponse create(SoundtrackRequest request) {
        return mapper.toResponse(soundtracks.save(apply(request, new Soundtrack())));
    }

    @Transactional
    public SoundtrackResponse update(Long id, SoundtrackRequest request) {
        return mapper.toResponse(soundtracks.save(apply(request, require(id))));
    }

    @Transactional
    public void delete(Long id) {
        soundtracks.delete(require(id));
    }

    private Soundtrack apply(SoundtrackRequest request, Soundtrack soundtrack) {
        soundtrack.setMovie(movie(request.movieId()));
        soundtrack.setTitle(request.title());
        soundtrack.setComposer(person(request.composerId()));
        soundtrack.setReleaseDate(request.releaseDate());
        soundtrack.setCover(media(request.coverMediaId()));
        return soundtrack;
    }

    private Soundtrack require(Long id) {
        return NotFoundException.require(soundtracks.findById(id), "Soundtrack", id);
    }

    private Movie movie(Long id) {
        return NotFoundException.require(movies.findById(id), "Movie", id);
    }

    private Person person(Long id) {
        return id == null ? null : NotFoundException.require(people.findById(id), "Person", id);
    }

    private MediaObject media(Long id) {
        return id == null ? null : NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
