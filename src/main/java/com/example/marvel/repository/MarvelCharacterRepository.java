package com.example.marvel.repository;

import com.example.marvel.entity.MarvelCharacter;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface MarvelCharacterRepository extends JpaRepository<MarvelCharacter, Long> {

    Optional<MarvelCharacter> findBySlug(String slug);

    boolean existsBySlug(String slug);

    List<MarvelCharacter> findAllByOrderByNameAsc();
}
