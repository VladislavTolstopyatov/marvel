package com.example.marvel.repository;

import com.example.marvel.entity.Person;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PersonRepository extends JpaRepository<Person, Long> {

    Optional<Person> findBySlug(String slug);

    boolean existsBySlug(String slug);

    List<Person> findAllByOrderByFullNameAsc();
}
