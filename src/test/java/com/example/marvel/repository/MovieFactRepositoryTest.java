package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieFact;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class MovieFactRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MovieFactRepository facts;

    @Autowired
    private MovieRepository movies;

    @Test
    void listsFilmingFactsInGivenOrder() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        facts.save(fact(movie, "Костюм весил больше 30 кг.", 2));
        facts.save(fact(movie, "Часть сцен снимали на базе Эдвардс.", 0));

        assertThat(facts.findByMovieIdOrderBySortOrderAsc(movie.getId()))
                .extracting(MovieFact::getSortOrder)
                .containsExactly(0, 2);
    }

    @Test
    void adminCanEditAndDeleteFact() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        MovieFact fact = facts.save(fact(movie, "Черновик факта", 0));
        fact.setBody("Роберт Дауни-младший импровизировал большую часть диалогов.");
        facts.save(fact);

        assertThat(facts.findByMovieIdOrderBySortOrderAsc(movie.getId()))
                .extracting(MovieFact::getBody)
                .containsExactly("Роберт Дауни-младший импровизировал большую часть диалогов.");

        facts.deleteById(fact.getId());

        assertThat(facts.findByMovieIdOrderBySortOrderAsc(movie.getId())).isEmpty();
    }

    private static MovieFact fact(Movie movie, String body, int sortOrder) {
        MovieFact fact = new MovieFact();
        fact.setMovie(movie);
        fact.setBody(body);
        fact.setSortOrder(sortOrder);
        return fact;
    }
}
