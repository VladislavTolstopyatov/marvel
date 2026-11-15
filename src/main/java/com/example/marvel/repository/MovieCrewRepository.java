package com.example.marvel.repository;

import com.example.marvel.entity.MovieCrew;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MovieCrewRepository extends JpaRepository<MovieCrew, Long> {

    List<MovieCrew> findByMovieIdOrderByCreditOrderAsc(Long movieId);

    List<MovieCrew> findByPersonId(Long personId);
}
