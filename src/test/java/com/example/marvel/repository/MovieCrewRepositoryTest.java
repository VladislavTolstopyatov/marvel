package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieCrew;
import com.example.marvel.entity.Person;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class MovieCrewRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MovieCrewRepository crew;

    @Autowired
    private MovieRepository movies;

    @Autowired
    private PersonRepository people;

    @Autowired
    private CrewRoleRepository roles;

    @Test
    void findsCreditsByMovieAndPerson() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        Person director = people.save(CatalogFixtures.person("t-jon-favreau", "Jon Favreau"));
        MovieCrew credit = new MovieCrew();
        credit.setMovie(movie);
        credit.setPerson(director);
        credit.setCrewRole(roles.findByCode("director").orElseThrow());
        credit.setCreditOrder(1);
        crew.save(credit);

        assertThat(crew.findByMovieIdOrderByCreditOrderAsc(movie.getId())).containsExactly(credit);
        assertThat(crew.findByPersonId(director.getId())).containsExactly(credit);
    }

    @Test
    void adminCanDeleteCredit() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        Person director = people.save(CatalogFixtures.person("t-jon-favreau", "Jon Favreau"));
        MovieCrew credit = new MovieCrew();
        credit.setMovie(movie);
        credit.setPerson(director);
        credit.setCrewRole(roles.findByCode("director").orElseThrow());
        credit.setCreditOrder(1);
        crew.save(credit);

        crew.deleteById(credit.getId());

        assertThat(crew.findByMovieIdOrderByCreditOrderAsc(movie.getId())).isEmpty();
    }
}
