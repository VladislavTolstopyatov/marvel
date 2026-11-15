package com.example.marvel.repository;

import com.example.marvel.entity.MovieCast;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MovieCastRepository extends JpaRepository<MovieCast, Long> {

    List<MovieCast> findByMovieIdOrderByBillingOrderAsc(Long movieId);

    List<MovieCast> findByPersonId(Long personId);

    List<MovieCast> findByCharacterId(Long characterId);
}
