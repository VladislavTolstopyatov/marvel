package com.example.marvel.service;

import com.example.marvel.dto.SoundtrackRequest;
import com.example.marvel.dto.SoundtrackResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.Person;
import com.example.marvel.entity.Soundtrack;
import com.example.marvel.entity.Track;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.SoundtrackMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.MovieRepository;
import com.example.marvel.repository.PersonRepository;
import com.example.marvel.repository.SoundtrackRepository;
import com.example.marvel.repository.TrackRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SoundtrackService {

    private final SoundtrackRepository soundtracks;
    private final MovieRepository movies;
    private final PersonRepository people;
    private final MediaObjectRepository mediaObjects;
    private final TrackRepository tracks;
    private final SoundtrackMapper mapper;
    private final MediaStorageService storage;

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
    public SoundtrackResponse create(SoundtrackRequest request, MultipartFile cover) {
        Soundtrack soundtrack = apply(request, new Soundtrack());
        if (cover != null && !cover.isEmpty()) {
            soundtrack.setCover(mediaObjects.save(storage.upload(cover)));
        }
        return mapper.toResponse(soundtracks.save(soundtrack));
    }

    @Transactional
    public SoundtrackResponse update(Long id, SoundtrackRequest request, MultipartFile cover) {
        Soundtrack soundtrack = require(id);
        apply(request, soundtrack);
        if (cover != null && !cover.isEmpty()) {
            // старую обложку удаляем из MinIO, новую загружаем на её место
            deleteMedia(soundtrack.getCover());
            soundtrack.setCover(mediaObjects.save(storage.upload(cover)));
        }
        return mapper.toResponse(soundtracks.save(soundtrack));
    }

    @Transactional
    public void delete(Long id) {
        Soundtrack soundtrack = require(id);
        List<MediaObject> files = new ArrayList<>();
        if (soundtrack.getCover() != null) {
            files.add(soundtrack.getCover());
        }
        for (Track track : tracks.findBySoundtrackIdOrderByTrackNumberAsc(id)) {
            if (track.getAudio() != null) {
                files.add(track.getAudio());
            }
        }
        soundtracks.delete(soundtrack);
        files.forEach(this::deleteMedia);
    }

    private Soundtrack apply(SoundtrackRequest request, Soundtrack soundtrack) {
        soundtrack.setMovie(movie(request.movieId()));
        soundtrack.setTitle(request.title());
        soundtrack.setComposer(person(request.composerId()));
        soundtrack.setReleaseDate(request.releaseDate());
        if (request.coverMediaId() != null) {
            soundtrack.setCover(media(request.coverMediaId()));
        }
        return soundtrack;
    }

    private void deleteMedia(MediaObject media) {
        if (media == null) {
            return;
        }
        storage.delete(media);
        mediaObjects.delete(media);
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
