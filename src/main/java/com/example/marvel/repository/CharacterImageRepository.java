package com.example.marvel.repository;

import com.example.marvel.entity.CharacterImage;
import com.example.marvel.entity.ProfileImageRole;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CharacterImageRepository extends JpaRepository<CharacterImage, Long> {

    List<CharacterImage> findByCharacterIdOrderBySortOrderAsc(Long characterId);

    List<CharacterImage> findByCharacterIdAndRole(Long characterId, ProfileImageRole role);

    Optional<CharacterImage> findByCharacterIdAndPrimaryTrue(Long characterId);
}
