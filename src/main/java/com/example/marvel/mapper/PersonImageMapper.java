package com.example.marvel.mapper;

import com.example.marvel.dto.PersonImageResponse;
import com.example.marvel.entity.PersonImage;
import com.example.marvel.entity.ProfileImageRole;
import org.springframework.stereotype.Component;

@Component
public class PersonImageMapper {

    public PersonImageResponse toResponse(PersonImage image) {
        return new PersonImageResponse(
                image.getId(),
                image.getPerson() == null ? null : image.getPerson().getId(),
                image.getMediaObject() == null ? null : image.getMediaObject().getId(),
                image.getRole(),
                image.getAltText(),
                image.getSortOrder(),
                image.isPrimary()
        );
    }

    public ProfileImageRole roleOrDefault(ProfileImageRole role) {
        return role == null ? ProfileImageRole.PORTRAIT : role;
    }

    public int sortOrder(Integer sortOrder) {
        return sortOrder == null ? 0 : sortOrder;
    }
}
