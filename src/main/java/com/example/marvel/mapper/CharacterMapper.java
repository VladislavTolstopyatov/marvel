package com.example.marvel.mapper;

import com.example.marvel.dto.CharacterRequest;
import com.example.marvel.dto.CharacterResponse;
import com.example.marvel.entity.MarvelCharacter;
import org.springframework.stereotype.Component;

@Component
public class CharacterMapper {

    public CharacterResponse toResponse(MarvelCharacter character) {
        return new CharacterResponse(
                character.getId(),
                character.getSlug(),
                character.getName(),
                character.getRealName(),
                character.getBiography(),
                character.getSpecies(),
                character.getFirstAppearance(),
                character.getCreatedAt(),
                character.getUpdatedAt()
        );
    }

    public MarvelCharacter toEntity(CharacterRequest request) {
        MarvelCharacter character = new MarvelCharacter();
        copy(request, character);
        return character;
    }

    public void copy(CharacterRequest request, MarvelCharacter character) {
        character.setSlug(request.slug());
        character.setName(request.name());
        character.setRealName(request.realName());
        character.setBiography(request.biography());
        character.setSpecies(request.species());
        character.setFirstAppearance(request.firstAppearance());
    }
}
