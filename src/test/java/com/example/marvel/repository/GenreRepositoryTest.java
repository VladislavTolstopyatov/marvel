package com.example.marvel.repository;

import com.example.marvel.entity.Genre;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class GenreRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private GenreRepository genres;

    @Test
    void findsSeededGenresBySlugAndName() {
        assertThat(genres.existsBySlug("action")).isTrue();
        assertThat(genres.findBySlug("sci-fi")).get().extracting(Genre::getName).isEqualTo("Фантастика");
        assertThat(genres.findAllByOrderByNameAsc())
                .extracting(Genre::getName)
                .containsExactly("Боевик", "Драма", "Комедия", "Приключения", "Фантастика", "Фэнтези");
    }

    @Test
    void adminCanAddAndDeleteGenre() {
        Genre genre = new Genre();
        genre.setSlug("thriller");
        genre.setName("Триллер");
        Long id = genres.save(genre).getId();

        genres.deleteById(id);

        assertThat(genres.findBySlug("thriller")).isEmpty();
    }
}
