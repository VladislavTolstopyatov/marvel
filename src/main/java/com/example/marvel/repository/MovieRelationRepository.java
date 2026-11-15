package com.example.marvel.repository;

import com.example.marvel.entity.MovieRelation;
import com.example.marvel.entity.MovieRelationId;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MovieRelationRepository extends JpaRepository<MovieRelation, MovieRelationId> {

    List<MovieRelation> findByMovie_Id(Long movieId);

    void deleteByMovie_IdAndRelatedMovie_Id(Long movieId, Long relatedMovieId);
}
