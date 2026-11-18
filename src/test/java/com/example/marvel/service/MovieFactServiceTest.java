package com.example.marvel.service;

import com.example.marvel.dto.MovieFactRequest;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieFact;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieFactMapper;
import com.example.marvel.repository.MovieFactRepository;
import com.example.marvel.repository.MovieRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MovieFactServiceTest {

    @Mock
    private MovieFactRepository facts;

    @Mock
    private MovieRepository movies;

    private MovieFactService service;

    @BeforeEach
    void setUp() {
        service = new MovieFactService(facts, movies, new MovieFactMapper());
    }

    @Test
    void listsFactsOfMovie() {
        when(facts.findByMovieIdOrderBySortOrderAsc(1L)).thenReturn(List.of(fact()));

        assertEquals("Shot in studio", service.findByMovie(1L).get(0).body());
    }

    @Test
    void defaultsSortOrderWhenMissing() {
        when(movies.findById(1L)).thenReturn(Optional.of(movie()));
        when(facts.save(org.mockito.ArgumentMatchers.any(MovieFact.class))).thenAnswer(invocation -> {
            MovieFact saved = invocation.getArgument(0);
            saved.setId(3L);
            return saved;
        });

        var response = service.create(new MovieFactRequest(1L, "Shot in studio", null));

        assertEquals(0, response.sortOrder());
        ArgumentCaptor<MovieFact> saved = ArgumentCaptor.forClass(MovieFact.class);
        verify(facts).save(saved.capture());
        assertEquals(0, saved.getValue().getSortOrder());
    }

    @Test
    void reportsMissingMovie() {
        when(movies.findById(9L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.create(new MovieFactRequest(9L, "Shot in studio", 1)));
    }

    private Movie movie() {
        Movie movie = new Movie();
        movie.setId(1L);
        return movie;
    }

    private MovieFact fact() {
        MovieFact fact = new MovieFact();
        fact.setId(3L);
        fact.setMovie(movie());
        fact.setBody("Shot in studio");
        fact.setSortOrder(1);
        return fact;
    }
}
