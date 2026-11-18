package com.example.marvel.repository;

import com.example.marvel.entity.Soundtrack;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SoundtrackRepository extends JpaRepository<Soundtrack, Long> {

    List<Soundtrack> findByMovieIdOrderByTitleAsc(Long movieId);

    List<Soundtrack> findAllByOrderByMovieIdAscTitleAsc();
}
