package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import com.example.marvel.entity.Soundtrack;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class SoundtrackRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private SoundtrackRepository soundtracks;

    @Autowired
    private MovieRepository movies;

    @Autowired
    private PersonRepository people;

    @Test
    void listsSoundtracksOfMovieByTitle() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        soundtracks.save(album(movie, "Songs"));
        soundtracks.save(album(movie, "Score"));

        assertThat(soundtracks.findByMovieIdOrderByTitleAsc(movie.getId()))
                .extracting(Soundtrack::getTitle)
                .containsExactly("Score", "Songs");
    }

    @Test
    void adminCanDeleteSoundtrack() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        Soundtrack score = soundtracks.save(album(movie, "Score"));

        soundtracks.deleteById(score.getId());

        assertThat(soundtracks.findByMovieIdOrderByTitleAsc(movie.getId())).isEmpty();
    }

    private Soundtrack album(Movie movie, String title) {
        Soundtrack soundtrack = new Soundtrack();
        soundtrack.setMovie(movie);
        soundtrack.setTitle(title);
        soundtrack.setComposer(people.save(CatalogFixtures.person(title.toLowerCase() + "-composer", title + " Composer")));
        return soundtrack;
    }
}
