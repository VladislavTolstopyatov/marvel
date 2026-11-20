package com.example.marvel.service;

import com.example.marvel.dto.MovieImageRequest;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieImage;
import com.example.marvel.entity.MovieImageRole;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieImageMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.MovieImageRepository;
import com.example.marvel.repository.MovieRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MovieImageServiceTest {

    @Mock
    private MovieImageRepository images;

    @Mock
    private MovieRepository movies;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private MediaStorageService storage;

    private MovieImageService service;

    @BeforeEach
    void setUp() {
        service = new MovieImageService(images, movies, mediaObjects, new MovieImageMapper(), storage);
    }

    @Test
    void findsPrimaryPoster() {
        when(images.findByMovieIdAndRoleAndPrimaryTrue(1L, MovieImageRole.POSTER)).thenReturn(Optional.of(image()));
        when(images.findByMovieIdAndRoleAndPrimaryTrue(1L, MovieImageRole.LOGO)).thenReturn(Optional.empty());

        assertTrue(service.findPrimary(1L, MovieImageRole.POSTER).primary());
        assertThrows(NotFoundException.class, () -> service.findPrimary(1L, MovieImageRole.LOGO));
    }

    @Test
    void defaultsRoleAndSortOrder() {
        when(movies.findById(1L)).thenReturn(Optional.of(movie()));
        when(mediaObjects.findById(2L)).thenReturn(Optional.of(media()));
        when(images.save(org.mockito.ArgumentMatchers.any(MovieImage.class))).thenAnswer(invocation -> invocation.getArgument(0));

        service.create(new MovieImageRequest(1L, 2L, null, "poster", null, true), null);

        ArgumentCaptor<MovieImage> saved = ArgumentCaptor.forClass(MovieImage.class);
        verify(images).save(saved.capture());
        assertEquals(MovieImageRole.POSTER, saved.getValue().getRole());
        assertEquals(0, saved.getValue().getSortOrder());
    }

    private Movie movie() {
        Movie movie = new Movie();
        movie.setId(1L);
        return movie;
    }

    private MediaObject media() {
        MediaObject media = new MediaObject();
        media.setId(2L);
        return media;
    }

    private MovieImage image() {
        MovieImage image = new MovieImage();
        image.setId(5L);
        image.setMovie(movie());
        image.setMediaObject(media());
        image.setRole(MovieImageRole.POSTER);
        image.setSortOrder(0);
        image.setPrimary(true);
        return image;
    }
}
