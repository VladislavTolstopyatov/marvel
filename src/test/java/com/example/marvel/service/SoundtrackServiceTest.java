package com.example.marvel.service;

import com.example.marvel.dto.SoundtrackRequest;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.Soundtrack;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.SoundtrackMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.MovieRepository;
import com.example.marvel.repository.PersonRepository;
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
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class SoundtrackServiceTest {

    @Mock
    private SoundtrackRepository soundtracks;

    @Mock
    private MovieRepository movies;

    @Mock
    private PersonRepository people;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private TrackRepository tracks;

    @Mock
    private MediaStorageService storage;

    private SoundtrackService service;

    @BeforeEach
    void setUp() {
        service = new SoundtrackService(soundtracks, movies, people, mediaObjects, tracks, new SoundtrackMapper(), storage);
    }

    @Test
    void listsSoundtracksOfMovie() {
        Soundtrack soundtrack = soundtrack();
        when(soundtracks.findByMovieIdOrderByTitleAsc(1L)).thenReturn(List.of(soundtrack));

        assertEquals("Iron Man", service.findByMovie(1L).get(0).title());
    }

    @Test
    void createsSoundtrackWithoutComposerOrCover() {
        when(movies.findById(1L)).thenReturn(Optional.of(movie()));
        when(soundtracks.save(any(Soundtrack.class))).thenAnswer(invocation -> {
            Soundtrack saved = invocation.getArgument(0);
            saved.setId(4L);
            return saved;
        });

        var response = service.create(new SoundtrackRequest(1L, "Iron Man", null, null, null), null);

        assertNull(response.composerId());
        assertNull(response.coverMediaId());
        verify(people, never()).findById(any());
        verify(mediaObjects, never()).findById(any());
    }

    @Test
    void reportsMissingSoundtrack() {
        when(soundtracks.findById(9L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.delete(9L));
    }

    private Movie movie() {
        Movie movie = new Movie();
        movie.setId(1L);
        return movie;
    }

    private Soundtrack soundtrack() {
        Soundtrack soundtrack = new Soundtrack();
        soundtrack.setId(4L);
        soundtrack.setMovie(movie());
        soundtrack.setTitle("Iron Man");
        return soundtrack;
    }
}
