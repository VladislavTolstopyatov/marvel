package com.example.marvel.dto;

import com.example.marvel.entity.CharacterRelationKind;

public record CharacterRelationResponse(
        Long id,
        Long characterId,
        Long relatedCharacterId,
        CharacterRelationKind relation
) {
}
