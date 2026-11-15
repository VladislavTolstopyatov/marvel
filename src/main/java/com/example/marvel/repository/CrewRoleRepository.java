package com.example.marvel.repository;

import com.example.marvel.entity.CrewRole;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface CrewRoleRepository extends JpaRepository<CrewRole, Long> {

    Optional<CrewRole> findByCode(String code);
}
