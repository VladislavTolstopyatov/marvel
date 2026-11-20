package com.example.marvel.service;

import com.example.marvel.dto.CharacterImageRequest;
import com.example.marvel.dto.CharacterImageResponse;
import com.example.marvel.entity.CharacterImage;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.ProfileImageRole;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterImageMapper;
import com.example.marvel.repository.CharacterImageRepository;
import com.example.marvel.repository.MarvelCharacterRepository;
import com.example.marvel.repository.MediaObjectRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CharacterImageService {

    private final CharacterImageRepository images;
    private final MarvelCharacterRepository characters;
    private final MediaObjectRepository mediaObjects;
    private final CharacterImageMapper mapper;
    private final MediaStorageService storage;

    public List<CharacterImageResponse> findByCharacter(Long characterId) {
        return images.findByCharacterIdOrderBySortOrderAsc(characterId).stream().map(mapper::toResponse).toList();
    }

    public CharacterImageResponse findPrimary(Long characterId) {
        return mapper.toResponse(NotFoundException.require(
                images.findByCharacterIdAndPrimaryTrue(characterId),
                "Primary portrait",
                characterId
        ));
    }

    public CharacterImageResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public CharacterImageResponse create(CharacterImageRequest request, MultipartFile file) {
        CharacterImage image = new CharacterImage();
        apply(request, image);
        if (file != null && !file.isEmpty()) {
            image.setMediaObject(mediaObjects.save(storage.upload(file)));
        }
        return mapper.toResponse(images.save(image));
    }

    @Transactional
    public CharacterImageResponse update(Long id, CharacterImageRequest request, MultipartFile file) {
        CharacterImage image = require(id);
        apply(request, image);
        if (file != null && !file.isEmpty()) {
            deleteMedia(image.getMediaObject());
            image.setMediaObject(mediaObjects.save(storage.upload(file)));
        }
        return mapper.toResponse(images.save(image));
    }

    @Transactional
    public void delete(Long id) {
        CharacterImage image = require(id);
        MediaObject media = image.getMediaObject();
        images.delete(image);
        deleteMedia(media);
    }

    private CharacterImage apply(CharacterImageRequest request, CharacterImage image) {
        image.setCharacter(character(request.characterId()));
        image.setMediaObject(media(request.mediaObjectId()));
        image.setRole(request.role() == null ? ProfileImageRole.PORTRAIT : request.role());
        image.setAltText(request.altText());
        image.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
        image.setPrimary(request.primary());
        return image;
    }

    private void deleteMedia(MediaObject media) {
        if (media == null) {
            return;
        }
        storage.delete(media);
        mediaObjects.delete(media);
    }

    private CharacterImage require(Long id) {
        return NotFoundException.require(images.findById(id), "Character image", id);
    }

    private MarvelCharacter character(Long id) {
        return NotFoundException.require(characters.findById(id), "Character", id);
    }

    private MediaObject media(Long id) {
        return id == null ? null : NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
