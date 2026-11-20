package com.example.marvel.repository;

import com.example.marvel.entity.PersonImage;
import com.example.marvel.entity.ProfileImageRole;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PersonImageRepository extends JpaRepository<PersonImage, Long> {

    List<PersonImage> findByPersonIdOrderBySortOrderAsc(Long personId);

    List<PersonImage> findByPersonIdAndRole(Long personId, ProfileImageRole role);

    Optional<PersonImage> findByPersonIdAndPrimaryTrue(Long personId);
}
