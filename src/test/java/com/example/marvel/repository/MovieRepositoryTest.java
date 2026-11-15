package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class MovieRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MovieRepository movies;

    @Test
    void listsMoviesByReleaseDateAndByChronology() {
        movies.save(CatalogFixtures.movie("avengers", "The Avengers", LocalDate.of(2012, 5, 4), 3));
        movies.save(CatalogFixtures.movie("secret-wars", "Secret Wars", null, null));
        movies.save(CatalogFixtures.movie("iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));

        assertThat(movies.findAllByOrderByReleaseDateAscTitleAsc())
                .extracting(Movie::getSlug)
                .containsExactly("iron-man", "avengers", "secret-wars");
        assertThat(movies.findAllByOrderByChronologyOrderAscTitleAsc())
                .extracting(Movie::getSlug)
                .containsExactly("iron-man", "avengers", "secret-wars");
    }

    @Test
    void adminCanEditAndDeleteMovie() {
        Movie movie = movies.save(CatalogFixtures.movie("iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        movie.setTitle("Железный человек");
        movies.save(movie);

        assertThat(movies.findBySlug("iron-man")).get().extracting(Movie::getTitle).isEqualTo("Железный человек");
        assertThat(movies.existsBySlug("iron-man")).isTrue();

        movies.deleteById(movie.getId());

        assertThat(movies.findBySlug("iron-man")).isEmpty();
    }
}
