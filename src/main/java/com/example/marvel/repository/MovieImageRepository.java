package com.example.marvel.repository;

import com.example.marvel.entity.MovieImage;
import com.example.marvel.entity.MovieImageRole;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface MovieImageRepository extends JpaRepository<MovieImage, Long> {

    List<MovieImage> findByMovieIdOrderBySortOrderAsc(Long movieId);

    Optional<MovieImage> findByMovieIdAndRoleAndPrimaryTrue(Long movieId, MovieImageRole role);
}
