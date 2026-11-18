package com.example.marvel.mapper;

import com.example.marvel.dto.CharacterImageResponse;
import com.example.marvel.entity.CharacterImage;
import org.springframework.stereotype.Component;

@Component
public class CharacterImageMapper {

    public CharacterImageResponse toResponse(CharacterImage image) {
        return new CharacterImageResponse(
                image.getId(),
                image.getCharacter() == null ? null : image.getCharacter().getId(),
                image.getMediaObject() == null ? null : image.getMediaObject().getId(),
                image.getRole(),
                image.getAltText(),
                image.getSortOrder(),
                image.isPrimary()
        );
    }
}
