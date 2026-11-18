package com.example.marvel.service;

import com.example.marvel.dto.MovieCastRequest;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieCast;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieCastMapper;
import com.example.marvel.repository.MarvelCharacterRepository;
import com.example.marvel.repository.MovieCastRepository;
import com.example.marvel.repository.MovieRepository;
import com.example.marvel.repository.PersonRepository;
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
class MovieCastServiceTest {

    @Mock
    private MovieCastRepository cast;

    @Mock
    private MovieRepository movies;

    @Mock
    private PersonRepository people;

    @Mock
    private MarvelCharacterRepository characters;

    private MovieCastService service;

    @BeforeEach
    void setUp() {
        service = new MovieCastService(cast, movies, people, characters, new MovieCastMapper());
    }

    @Test
    void listsCastByMovie() {
        when(cast.findByMovieIdOrderByBillingOrderAsc(1L)).thenReturn(List.of(member()));

        assertEquals(1, service.findByMovie(1L).get(0).billingOrder());
    }

    @Test
    void requiresPersonOrCharacter() {
        assertThrows(IllegalArgumentException.class, () -> service.create(new MovieCastRequest(1L, null, null, 1)));
        verify(movies, never()).findById(any());
    }

    @Test
    void createsCastWithCharacterOnly() {
        when(movies.findById(1L)).thenReturn(Optional.of(movie()));
        when(characters.findById(3L)).thenReturn(Optional.of(character()));
        when(cast.save(any(MovieCast.class))).thenAnswer(invocation -> {
            MovieCast saved = invocation.getArgument(0);
            saved.setId(7L);
            return saved;
        });

        var response = service.create(new MovieCastRequest(1L, null, 3L, 1));

        assertEquals(7L, response.id());
        assertNull(response.personId());
        assertEquals(3L, response.characterId());
        verify(people, never()).findById(any());
    }

    @Test
    void reportsMissingCastEntry() {
        when(cast.findById(9L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.delete(9L));
    }

    private Movie movie() {
        Movie movie = new Movie();
        movie.setId(1L);
        return movie;
    }

    private MarvelCharacter character() {
        MarvelCharacter character = new MarvelCharacter();
        character.setId(3L);
        return character;
    }

    private MovieCast member() {
        MovieCast member = new MovieCast();
        member.setId(7L);
        member.setMovie(movie());
        member.setCharacter(character());
        member.setBillingOrder(1);
        return member;
    }
}
