package com.example.marvel.repository;

import com.example.marvel.entity.CharacterRelation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface CharacterRelationRepository extends JpaRepository<CharacterRelation, Long> {

    List<CharacterRelation> findByCharacterId(Long characterId);

    @Query("""
            select relation
            from CharacterRelation relation
            where relation.character.id = :characterId
               or relation.relatedCharacter.id = :characterId
            """)
    List<CharacterRelation> findDiagramEdges(@Param("characterId") Long characterId);
}
