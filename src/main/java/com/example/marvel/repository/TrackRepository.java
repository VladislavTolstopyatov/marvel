package com.example.marvel.repository;

import com.example.marvel.entity.Track;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface TrackRepository extends JpaRepository<Track, Long> {

    List<Track> findBySoundtrackIdOrderByTrackNumberAsc(Long soundtrackId);
}
