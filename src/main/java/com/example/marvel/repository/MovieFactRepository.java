package com.example.marvel.repository;

import com.example.marvel.entity.MovieFact;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MovieFactRepository extends JpaRepository<MovieFact, Long> {

    List<MovieFact> findByMovieIdOrderBySortOrderAsc(Long movieId);

    List<MovieFact> findAllByOrderByMovieIdAscSortOrderAsc();
}
