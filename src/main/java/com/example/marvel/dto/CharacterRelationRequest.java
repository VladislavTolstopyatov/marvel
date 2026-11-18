package com.example.marvel.dto;

import com.example.marvel.entity.CharacterRelationKind;

public record CharacterRelationRequest(
        Long characterId,
        Long relatedCharacterId,
        CharacterRelationKind relation
) {
}
