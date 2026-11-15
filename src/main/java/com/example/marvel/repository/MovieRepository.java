package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface MovieRepository extends JpaRepository<Movie, Long> {

    Optional<Movie> findBySlug(String slug);

    boolean existsBySlug(String slug);

    List<Movie> findAllByOrderByReleaseDateAscTitleAsc();

    List<Movie> findAllByOrderByChronologyOrderAscTitleAsc();
}
