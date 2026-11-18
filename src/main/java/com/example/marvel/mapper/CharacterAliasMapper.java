package com.example.marvel.mapper;

import com.example.marvel.dto.CharacterAliasResponse;
import com.example.marvel.entity.CharacterAlias;
import org.springframework.stereotype.Component;

@Component
public class CharacterAliasMapper {

    public CharacterAliasResponse toResponse(CharacterAlias alias) {
        return new CharacterAliasResponse(
                alias.getId(),
                alias.getCharacter() == null ? null : alias.getCharacter().getId(),
                alias.getAlias()
        );
    }
}
