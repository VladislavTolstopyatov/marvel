package com.example.marvel.repository;

import com.example.marvel.entity.McuPhase;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface McuPhaseRepository extends JpaRepository<McuPhase, Long> {

    Optional<McuPhase> findByName(String name);

    List<McuPhase> findAllByOrderBySortOrderAsc();
}
