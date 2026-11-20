package com.example.marvel.service;

import com.example.marvel.dto.MovieRequest;
import com.example.marvel.entity.McuPhase;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieStatus;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieMapper;
import com.example.marvel.repository.McuPhaseRepository;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.MovieImageRepository;
import com.example.marvel.repository.MovieRepository;
import com.example.marvel.repository.SoundtrackRepository;
import com.example.marvel.repository.TrackRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MovieServiceTest {

    @Mock
    private MovieRepository movies;

    @Mock
    private McuPhaseRepository phases;

    @Mock
    private MediaStorageService storage;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private MovieImageRepository movieImages;

    @Mock
    private SoundtrackRepository soundtracks;

    @Mock
    private TrackRepository tracks;

    private MovieService service;

    @BeforeEach
    void setUp() {
        service = new MovieService(movies, phases, new MovieMapper(), storage, mediaObjects, movieImages, soundtracks, tracks);
    }

    @Test
    void listsByReleaseDateAndChronology() {
        Movie movie = movie(1L, "iron-man");
        when(movies.findAllByOrderByReleaseDateAscTitleAsc()).thenReturn(List.of(movie));
        when(movies.findAllByOrderByChronologyOrderAscTitleAsc()).thenReturn(List.of(movie));

        assertEquals("Iron Man", service.findByReleaseDate().get(0).title());
        assertEquals(1, service.findByChronology().size());
    }

    @Test
    void findsBySlugAndReportsMissingMovie() {
        when(movies.findBySlug("iron-man")).thenReturn(Optional.of(movie(1L, "iron-man")));
        when(movies.findById(9L)).thenReturn(Optional.empty());
        when(movies.existsBySlug("iron-man")).thenReturn(true);

        assertEquals(1L, service.findBySlug("iron-man").id());
        assertTrue(service.slugExists("iron-man"));
        assertThrows(NotFoundException.class, () -> service.findById(9L));
    }

    @Test
    void createsMovieWithPhaseAndDefaultStatus() {
        McuPhase phase = new McuPhase();
        phase.setId(3L);
        when(movies.existsBySlug("iron-man")).thenReturn(false);
        when(phases.findById(3L)).thenReturn(Optional.of(phase));
        when(movies.save(any(Movie.class))).thenAnswer(invocation -> {
            Movie saved = invocation.getArgument(0);
            saved.setId(1L);
            return saved;
        });

        var response = service.create(request(3L), null);

        assertEquals(MovieStatus.ANNOUNCED, response.status());
        assertEquals(3L, response.phaseId());
        assertEquals(1, response.chronologyOrder());
    }

    @Test
    void rejectsDuplicateSlugAndMissingPhase() {
        when(movies.existsBySlug("iron-man")).thenReturn(true);
        assertThrows(ConflictException.class, () -> service.create(request(null), null));

        when(movies.existsBySlug("iron-man")).thenReturn(false);
        when(phases.findById(9L)).thenReturn(Optional.empty());
        assertThrows(NotFoundException.class, () -> service.create(request(9L), null));
        verify(movies, never()).save(any());
    }

    @Test
    void updatesOwnSlugAndRejectsTakenSlug() {
        Movie movie = movie(1L, "iron-man");
        when(movies.findById(1L)).thenReturn(Optional.of(movie));
        when(movies.save(any(Movie.class))).thenAnswer(invocation -> invocation.getArgument(0));

        assertEquals("Iron Man 2", service.update(1L, renamed("iron-man"), null).title());
        verify(movies, never()).existsBySlug(any());

        when(movies.existsBySlug("thor")).thenReturn(true);
        assertThrows(ConflictException.class, () -> service.update(1L, renamed("thor"), null));
    }

    @Test
    void deletesExistingMovie() {
        Movie movie = movie(1L, "iron-man");
        when(movies.findById(1L)).thenReturn(Optional.of(movie));

        service.delete(1L);

        verify(movies).delete(movie);
    }

    private MovieRequest request(Long phaseId) {
        return new MovieRequest("iron-man", "Iron Man", null, null, null, null, 126, null, phaseId, null, 1);
    }

    private MovieRequest renamed(String slug) {
        return new MovieRequest(slug, "Iron Man 2", null, null, null, null, 126, null, null, null, 2);
    }

    private Movie movie(Long id, String slug) {
        Movie movie = new Movie();
        movie.setId(id);
        movie.setSlug(slug);
        movie.setTitle("Iron Man");
        movie.setStatus(MovieStatus.RELEASED);
        return movie;
    }
}
