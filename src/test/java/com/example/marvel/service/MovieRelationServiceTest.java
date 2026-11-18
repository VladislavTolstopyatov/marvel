package com.example.marvel.service;

import com.example.marvel.dto.MovieRelationRequest;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieRelation;
import com.example.marvel.entity.MovieRelationId;
import com.example.marvel.entity.MovieRelationKind;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieRelationMapper;
import com.example.marvel.repository.MovieRelationRepository;
import com.example.marvel.repository.MovieRepository;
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
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MovieRelationServiceTest {

    @Mock
    private MovieRelationRepository relations;

    @Mock
    private MovieRepository movies;

    private MovieRelationService service;

    @BeforeEach
    void setUp() {
        service = new MovieRelationService(relations, movies, new MovieRelationMapper());
    }

    @Test
    void listsRelationsOfMovie() {
        when(relations.findByMovie_Id(1L)).thenReturn(List.of(relation(MovieRelationKind.SEQUEL)));

        assertEquals(MovieRelationKind.SEQUEL, service.findByMovie(1L).get(0).relation());
    }

    @Test
    void rejectsSelfLink() {
        var request = new MovieRelationRequest(1L, 1L, MovieRelationKind.SEQUEL);

        assertThrows(IllegalArgumentException.class, () -> service.create(request));
        verify(movies, never()).findById(any());
    }

    @Test
    void createsRelationBetweenMovies() {
        when(movies.findById(1L)).thenReturn(Optional.of(movie(1L)));
        when(movies.findById(2L)).thenReturn(Optional.of(movie(2L)));
        when(relations.save(any(MovieRelation.class))).thenAnswer(invocation -> invocation.getArgument(0));

        var response = service.create(new MovieRelationRequest(1L, 2L, MovieRelationKind.SPIN_OFF));

        assertEquals(2L, response.relatedMovieId());
        assertEquals(MovieRelationKind.SPIN_OFF, response.relation());
    }

    @Test
    void updatesKindAndDeletesExistingRelation() {
        MovieRelation relation = relation(MovieRelationKind.SEQUEL);
        when(relations.findById(new MovieRelationId(1L, 2L))).thenReturn(Optional.of(relation));
        when(relations.save(any(MovieRelation.class))).thenAnswer(invocation -> invocation.getArgument(0));

        assertEquals(MovieRelationKind.PREQUEL, service.update(new MovieRelationRequest(1L, 2L, MovieRelationKind.PREQUEL)).relation());

        service.delete(1L, 2L);
        verify(relations).deleteByMovie_IdAndRelatedMovie_Id(1L, 2L);
    }

    @Test
    void reportsMissingRelation() {
        when(relations.findById(new MovieRelationId(1L, 9L))).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.find(1L, 9L));
    }

    private Movie movie(Long id) {
        Movie movie = new Movie();
        movie.setId(id);
        return movie;
    }

    private MovieRelation relation(MovieRelationKind kind) {
        MovieRelation relation = new MovieRelation();
        relation.setMovie(movie(1L));
        relation.setRelatedMovie(movie(2L));
        relation.setRelation(kind);
        return relation;
    }
}
