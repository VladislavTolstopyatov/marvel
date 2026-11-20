package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieImage;
import com.example.marvel.entity.MovieImageRole;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class MovieImageRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MovieImageRepository images;

    @Autowired
    private MovieRepository movies;

    @Autowired
    private MediaObjectRepository mediaObjects;

    @Test
    void findsImagesOfMovieAndPrimaryPoster() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        images.save(image(movie, "movies/1/stills/1.webp", MovieImageRole.STILL, 2, false));
        MovieImage poster = images.save(image(movie, "movies/1/poster/cover.webp", MovieImageRole.POSTER, 0, true));

        assertThat(images.findByMovieIdOrderBySortOrderAsc(movie.getId()))
                .extracting(MovieImage::getRole)
                .containsExactly(MovieImageRole.POSTER, MovieImageRole.STILL);
        assertThat(images.findByMovieIdAndRoleAndPrimaryTrue(movie.getId(), MovieImageRole.POSTER))
                .contains(poster);
    }

    @Test
    void adminCanDeleteImage() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        MovieImage poster = images.save(image(movie, "movies/1/poster/cover.webp", MovieImageRole.POSTER, 0, true));

        images.deleteById(poster.getId());

        assertThat(images.findByMovieIdOrderBySortOrderAsc(movie.getId())).isEmpty();
    }

    private MovieImage image(Movie movie, String key, MovieImageRole role, int sortOrder, boolean primary) {
        MovieImage image = new MovieImage();
        image.setMovie(movie);
        image.setMediaObject(mediaObjects.save(CatalogFixtures.media(key, "image/webp")));
        image.setRole(role);
        image.setSortOrder(sortOrder);
        image.setPrimary(primary);
        return image;
    }
}
