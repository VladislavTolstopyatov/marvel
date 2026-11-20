package com.example.marvel.repository;

import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieCast;
import com.example.marvel.entity.Person;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class MovieCastRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MovieCastRepository cast;

    @Autowired
    private MovieRepository movies;

    @Autowired
    private PersonRepository people;

    @Autowired
    private MarvelCharacterRepository characters;

    @Test
    void findsCastByMoviePersonAndCharacter() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        Person actor = people.save(CatalogFixtures.person("t-robert-downey-jr", "Robert Downey Jr."));
        MarvelCharacter character = characters.save(CatalogFixtures.character("t-tony-stark", "Tony Stark"));
        cast.save(member(movie, actor, character, 1));

        assertThat(cast.findByMovieIdOrderByBillingOrderAsc(movie.getId())).hasSize(1);
        assertThat(cast.findByPersonId(actor.getId())).hasSize(1);
        assertThat(cast.findByCharacterId(character.getId())).hasSize(1);
    }

    @Test
    void adminCanDeleteCastMember() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        Person actor = people.save(CatalogFixtures.person("t-jon-favreau", "Jon Favreau"));
        MovieCast member = cast.save(member(movie, actor, null, 1));

        cast.deleteById(member.getId());

        assertThat(cast.findByMovieIdOrderByBillingOrderAsc(movie.getId())).isEmpty();
    }

    private static MovieCast member(Movie movie, Person person, MarvelCharacter character, int billingOrder) {
        MovieCast member = new MovieCast();
        member.setMovie(movie);
        member.setPerson(person);
        member.setCharacter(character);
        member.setBillingOrder(billingOrder);
        return member;
    }
}
