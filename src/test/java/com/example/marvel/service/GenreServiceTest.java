package com.example.marvel.service;

import com.example.marvel.dto.GenreRequest;
import com.example.marvel.entity.Genre;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.GenreMapper;
import com.example.marvel.repository.GenreRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class GenreServiceTest {

    @Mock
    private GenreRepository genres;

    private GenreService service;

    @BeforeEach
    void setUp() {
        service = new GenreService(genres, new GenreMapper());
    }

    @Test
    void listsAndFindsBySlug() {
        Genre genre = genre(1L, "action", "Боевик");
        when(genres.findAllByOrderByNameAsc()).thenReturn(List.of(genre));
        when(genres.findBySlug("action")).thenReturn(Optional.of(genre));
        when(genres.existsBySlug("action")).thenReturn(true);

        assertEquals("Боевик", service.findAll().get(0).name());
        assertEquals(1L, service.findBySlug("action").id());
        assertTrue(service.slugExists("action"));
    }

    @Test
    void rejectsDuplicateSlugOnCreateAndUpdate() {
        when(genres.existsBySlug("action")).thenReturn(true);
        assertThrows(ConflictException.class, () -> service.create(new GenreRequest("action", "Боевик")));

        Genre genre = genre(1L, "action", "Боевик");
        when(genres.findById(1L)).thenReturn(Optional.of(genre));
        when(genres.existsBySlug("drama")).thenReturn(true);
        assertThrows(ConflictException.class, () -> service.update(1L, new GenreRequest("drama", "Драма")));
    }

    @Test
    void updatesSameSlugAndDeletesMissingGenre() {
        Genre genre = genre(1L, "action", "Боевик");
        when(genres.findById(1L)).thenReturn(Optional.of(genre));
        when(genres.save(any(Genre.class))).thenAnswer(invocation -> invocation.getArgument(0));

        assertEquals("Экшен", service.update(1L, new GenreRequest("action", "Экшен")).name());

        when(genres.findById(9L)).thenReturn(Optional.empty());
        assertThrows(NotFoundException.class, () -> service.delete(9L));
        verify(genres).save(genre);
    }

    private Genre genre(Long id, String slug, String name) {
        Genre genre = new Genre();
        genre.setId(id);
        genre.setSlug(slug);
        genre.setName(name);
        return genre;
    }
}
