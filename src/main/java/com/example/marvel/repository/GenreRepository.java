package com.example.marvel.repository;

import com.example.marvel.entity.Genre;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface GenreRepository extends JpaRepository<Genre, Long> {

    Optional<Genre> findBySlug(String slug);

    boolean existsBySlug(String slug);

    List<Genre> findAllByOrderByNameAsc();
}
