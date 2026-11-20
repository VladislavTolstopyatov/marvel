package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieRelation;
import com.example.marvel.entity.MovieRelationKind;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class MovieRelationRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private MovieRelationRepository relations;

    @Autowired
    private MovieRepository movies;

    @Test
    void linksSequelAndLetsAdminRemoveIt() {
        Movie ironMan = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        Movie ironMan2 = movies.save(CatalogFixtures.movie("t-iron-man-2", "Iron Man 2", LocalDate.of(2010, 5, 7), 2));
        MovieRelation sequel = new MovieRelation();
        sequel.setMovie(ironMan);
        sequel.setRelatedMovie(ironMan2);
        sequel.setRelation(MovieRelationKind.SEQUEL);
        relations.save(sequel);

        assertThat(relations.findByMovie_Id(ironMan.getId()))
                .extracting(MovieRelation::getRelation)
                .containsExactly(MovieRelationKind.SEQUEL);

        relations.deleteByMovie_IdAndRelatedMovie_Id(ironMan.getId(), ironMan2.getId());

        assertThat(relations.findByMovie_Id(ironMan.getId())).isEmpty();
    }
}
