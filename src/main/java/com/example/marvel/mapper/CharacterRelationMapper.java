package com.example.marvel.mapper;

import com.example.marvel.dto.CharacterRelationResponse;
import com.example.marvel.entity.CharacterRelation;
import org.springframework.stereotype.Component;

@Component
public class CharacterRelationMapper {

    public CharacterRelationResponse toResponse(CharacterRelation relation) {
        return new CharacterRelationResponse(
                relation.getId(),
                relation.getCharacter() == null ? null : relation.getCharacter().getId(),
                relation.getRelatedCharacter() == null ? null : relation.getRelatedCharacter().getId(),
                relation.getRelation()
        );
    }
}
