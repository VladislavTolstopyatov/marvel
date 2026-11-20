package com.example.marvel.service;

import com.example.marvel.dto.CharacterRequest;
import com.example.marvel.dto.CharacterResponse;
import com.example.marvel.entity.CharacterImage;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.ProfileImageRole;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CharacterMapper;
import com.example.marvel.repository.CharacterImageRepository;
import com.example.marvel.repository.MarvelCharacterRepository;
import com.example.marvel.repository.MediaObjectRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CharacterService {

    private final MarvelCharacterRepository characters;
    private final CharacterMapper mapper;
    private final MediaStorageService storage;
    private final MediaObjectRepository mediaObjects;
    private final CharacterImageRepository characterImages;

    public List<CharacterResponse> findAll() {
        return characters.findAllByOrderByNameAsc().stream().map(mapper::toResponse).toList();
    }

    public CharacterResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    public CharacterResponse findBySlug(String slug) {
        return mapper.toResponse(NotFoundException.require(characters.findBySlug(slug), "Character", slug));
    }

    public boolean slugExists(String slug) {
        return characters.existsBySlug(slug);
    }

    @Transactional
    public CharacterResponse create(CharacterRequest request, MultipartFile portrait) {
        if (characters.existsBySlug(request.slug())) {
            throw new ConflictException("Character slug already exists: " + request.slug());
        }
        MarvelCharacter character = mapper.toEntity(request);
        character = characters.save(character);
        if (portrait != null && !portrait.isEmpty()) {
            savePortrait(character, portrait);
        }
        return mapper.toResponse(character);
    }

    @Transactional
    public CharacterResponse update(Long id, CharacterRequest request, MultipartFile portrait) {
        MarvelCharacter character = require(id);
        if (!character.getSlug().equals(request.slug()) && characters.existsBySlug(request.slug())) {
            throw new ConflictException("Character slug already exists: " + request.slug());
        }
        mapper.copy(request, character);
        character = characters.save(character);
        if (portrait != null && !portrait.isEmpty()) {
            for (CharacterImage old : characterImages.findByCharacterIdAndRole(id, ProfileImageRole.PORTRAIT)) {
                characterImages.delete(old);
                deleteMedia(old.getMediaObject());
            }
            savePortrait(character, portrait);
        }
        return mapper.toResponse(character);
    }

    @Transactional
    public void delete(Long id) {
        MarvelCharacter character = require(id);
        List<MediaObject> files = new ArrayList<>();
        for (CharacterImage image : characterImages.findByCharacterIdOrderBySortOrderAsc(id)) {
            files.add(image.getMediaObject());
        }
        characters.delete(character);
        files.forEach(this::deleteMedia);
    }

    /** Загружает портрет в MinIO и прикрепляет его к персонажу как основное фото. */
    private void savePortrait(MarvelCharacter character, MultipartFile portrait) {
        MediaObject media = mediaObjects.save(storage.upload(portrait));
        CharacterImage image = new CharacterImage();
        image.setCharacter(character);
        image.setMediaObject(media);
        image.setRole(ProfileImageRole.PORTRAIT);
        image.setAltText(character.getName());
        image.setSortOrder(0);
        image.setPrimary(true);
        characterImages.save(image);
    }

    private void deleteMedia(MediaObject media) {
        if (media == null) {
            return;
        }
        storage.delete(media);
        mediaObjects.delete(media);
    }

    private MarvelCharacter require(Long id) {
        return NotFoundException.require(characters.findById(id), "Character", id);
    }
}
