package com.example.marvel.repository;

import com.example.marvel.entity.CharacterAlias;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CharacterAliasRepository extends JpaRepository<CharacterAlias, Long> {

    List<CharacterAlias> findByCharacterIdOrderByAliasAsc(Long characterId);
}
