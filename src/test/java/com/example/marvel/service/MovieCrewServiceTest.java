package com.example.marvel.service;

import com.example.marvel.dto.MovieCrewRequest;
import com.example.marvel.entity.CrewRole;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieCrew;
import com.example.marvel.entity.Person;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieCrewMapper;
import com.example.marvel.repository.CrewRoleRepository;
import com.example.marvel.repository.MovieCrewRepository;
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
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MovieCrewServiceTest {

    @Mock
    private MovieCrewRepository crew;

    @Mock
    private MovieRepository movies;

    @Mock
    private PersonRepository people;

    @Mock
    private CrewRoleRepository roles;

    private MovieCrewService service;

    @BeforeEach
    void setUp() {
        service = new MovieCrewService(crew, movies, people, roles, new MovieCrewMapper());
    }

    @Test
    void listsCrewByPerson() {
        when(crew.findByPersonId(2L)).thenReturn(List.of(credit()));

        assertEquals(2L, service.findByPerson(2L).get(0).personId());
    }

    @Test
    void createsCreditWhenReferencesExist() {
        when(movies.findById(1L)).thenReturn(Optional.of(movie()));
        when(people.findById(2L)).thenReturn(Optional.of(person()));
        when(roles.findById(3L)).thenReturn(Optional.of(role()));
        when(crew.save(any(MovieCrew.class))).thenAnswer(invocation -> {
            MovieCrew saved = invocation.getArgument(0);
            saved.setId(8L);
            return saved;
        });

        var response = service.create(new MovieCrewRequest(1L, 2L, 3L, 1));

        assertEquals(3L, response.crewRoleId());
        assertEquals(1, response.creditOrder());
    }

    @Test
    void reportsMissingRole() {
        when(movies.findById(1L)).thenReturn(Optional.of(movie()));
        when(people.findById(2L)).thenReturn(Optional.of(person()));
        when(roles.findById(9L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.create(new MovieCrewRequest(1L, 2L, 9L, 1)));
    }

    private Movie movie() {
        Movie movie = new Movie();
        movie.setId(1L);
        return movie;
    }

    private Person person() {
        Person person = new Person();
        person.setId(2L);
        return person;
    }

    private CrewRole role() {
        CrewRole role = new CrewRole();
        role.setId(3L);
        return role;
    }

    private MovieCrew credit() {
        MovieCrew credit = new MovieCrew();
        credit.setId(8L);
        credit.setMovie(movie());
        credit.setPerson(person());
        credit.setCrewRole(role());
        credit.setCreditOrder(1);
        return credit;
    }
}
