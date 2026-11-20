package com.example.marvel.service;

import com.example.marvel.dto.TrackRequest;
import com.example.marvel.dto.TrackResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Soundtrack;
import com.example.marvel.entity.Track;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.TrackMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.SoundtrackRepository;
import com.example.marvel.repository.TrackRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class TrackService {

    private final TrackRepository tracks;
    private final SoundtrackRepository soundtracks;
    private final MediaObjectRepository mediaObjects;
    private final TrackMapper mapper;
    private final MediaStorageService storage;

    public List<TrackResponse> findBySoundtrack(Long soundtrackId) {
        return tracks.findBySoundtrackIdOrderByTrackNumberAsc(soundtrackId).stream().map(mapper::toResponse).toList();
    }

    public TrackResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public TrackResponse create(TrackRequest request, MultipartFile audio) {
        Track track = new Track();
        apply(request, track);
        if (audio != null && !audio.isEmpty()) {
            // загруженный файл приоритетнее audioMediaId из request
            deleteMedia(track.getAudio());
            track.setAudio(mediaObjects.save(storage.upload(audio)));
        }
        return mapper.toResponse(tracks.save(track));
    }

    @Transactional
    public TrackResponse update(Long id, TrackRequest request, MultipartFile audio) {
        Track track = require(id);
        apply(request, track);
        if (audio != null && !audio.isEmpty()) {
            deleteMedia(track.getAudio());
            track.setAudio(mediaObjects.save(storage.upload(audio)));
        }
        return mapper.toResponse(tracks.save(track));
    }

    @Transactional
    public void delete(Long id) {
        Track track = require(id);
        MediaObject audio = track.getAudio();
        tracks.delete(track);
        deleteMedia(audio);
    }

    private void apply(TrackRequest request, Track track) {
        track.setSoundtrack(soundtrack(request.soundtrackId()));
        track.setTitle(request.title());
        track.setTrackNumber(request.trackNumber());
        track.setDurationSeconds(request.durationSeconds());
        track.setArtistName(request.artistName());
        track.setAudio(media(request.audioMediaId()));
    }

    private void deleteMedia(MediaObject media) {
        if (media == null) {
            return;
        }
        storage.delete(media);
        mediaObjects.delete(media);
    }

    private Track require(Long id) {
        return NotFoundException.require(tracks.findById(id), "Track", id);
    }

    private Soundtrack soundtrack(Long id) {
        return NotFoundException.require(soundtracks.findById(id), "Soundtrack", id);
    }

    private MediaObject media(Long id) {
        return id == null ? null : NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
