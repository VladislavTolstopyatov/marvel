package com.example.marvel.service;

import com.example.marvel.dto.MovieRequest;
import com.example.marvel.dto.MovieResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.McuPhase;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieImage;
import com.example.marvel.entity.MovieImageRole;
import com.example.marvel.entity.Soundtrack;
import com.example.marvel.entity.Track;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieMapper;
import com.example.marvel.repository.McuPhaseRepository;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.MovieImageRepository;
import com.example.marvel.repository.MovieRepository;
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
public class MovieService {

    private final MovieRepository movies;
    private final McuPhaseRepository phases;
    private final MovieMapper mapper;
    private final MediaStorageService storage;
    private final MediaObjectRepository mediaObjects;
    private final MovieImageRepository movieImages;
    private final SoundtrackRepository soundtracks;
    private final TrackRepository tracks;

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
    public MovieResponse create(MovieRequest request, MultipartFile poster) {
        if (movies.existsBySlug(request.slug())) {
            throw new ConflictException("Movie slug already exists: " + request.slug());
        }
        Movie movie = mapper.toEntity(request);
        movie.setPhase(phase(request.phaseId()));
        movie = movies.save(movie);
        if (poster != null && !poster.isEmpty()) {
            savePoster(movie, poster);
        }
        return mapper.toResponse(movie);
    }

    @Transactional
    public MovieResponse update(Long id, MovieRequest request, MultipartFile poster) {
        Movie movie = require(id);
        if (!movie.getSlug().equals(request.slug()) && movies.existsBySlug(request.slug())) {
            throw new ConflictException("Movie slug already exists: " + request.slug());
        }
        mapper.copy(request, movie);
        movie.setPhase(phase(request.phaseId()));
        movie = movies.save(movie);
        if (poster != null && !poster.isEmpty()) {
            // старый постер (и его файл в MinIO) удаляем, на его место встаёт новый
            for (MovieImage old : movieImages.findByMovieIdAndRole(id, MovieImageRole.POSTER)) {
                movieImages.delete(old);
                deleteMedia(old.getMediaObject());
            }
            savePoster(movie, poster);
        }
        return mapper.toResponse(movie);
    }

    @Transactional
    public void delete(Long id) {
        Movie movie = require(id);
        // собираем все файлы фильма (кадры, обложки саундтреков, аудио треков),
        // чтобы после каскадного удаления строк убрать их из MinIO
        List<MediaObject> files = new ArrayList<>();
        for (MovieImage image : movieImages.findByMovieIdOrderBySortOrderAsc(id)) {
            files.add(image.getMediaObject());
        }
        for (Soundtrack soundtrack : soundtracks.findByMovieIdOrderByTitleAsc(id)) {
            if (soundtrack.getCover() != null) {
                files.add(soundtrack.getCover());
            }
            for (Track track : tracks.findBySoundtrackIdOrderByTrackNumberAsc(soundtrack.getId())) {
                if (track.getAudio() != null) {
                    files.add(track.getAudio());
                }
            }
        }
        movies.delete(movie);
        files.forEach(this::deleteMedia);
    }

    /** Загружает постер в MinIO и прикрепляет его к фильму как основное изображение. */
    private void savePoster(Movie movie, MultipartFile poster) {
        MediaObject media = mediaObjects.save(storage.upload(poster));
        MovieImage image = new MovieImage();
        image.setMovie(movie);
        image.setMediaObject(media);
        image.setRole(MovieImageRole.POSTER);
        image.setAltText(movie.getTitle());
        image.setSortOrder(0);
        image.setPrimary(true);
        movieImages.save(image);
    }

    private void deleteMedia(MediaObject media) {
        if (media == null) {
            return;
        }
        storage.delete(media);
        mediaObjects.delete(media);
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
