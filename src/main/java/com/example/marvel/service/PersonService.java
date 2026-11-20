package com.example.marvel.service;

import com.example.marvel.dto.PersonRequest;
import com.example.marvel.dto.PersonResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Person;
import com.example.marvel.entity.PersonImage;
import com.example.marvel.entity.ProfileImageRole;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.PersonMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.PersonImageRepository;
import com.example.marvel.repository.PersonRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PersonService {

    private final PersonRepository people;
    private final PersonMapper mapper;
    private final MediaStorageService storage;
    private final MediaObjectRepository mediaObjects;
    private final PersonImageRepository personImages;

    public List<PersonResponse> findAll() {
        return people.findAllByOrderByFullNameAsc().stream().map(mapper::toResponse).toList();
    }

    public PersonResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    public PersonResponse findBySlug(String slug) {
        return mapper.toResponse(NotFoundException.require(people.findBySlug(slug), "Person", slug));
    }

    public boolean slugExists(String slug) {
        return people.existsBySlug(slug);
    }

    @Transactional
    public PersonResponse create(PersonRequest request, MultipartFile portrait) {
        if (people.existsBySlug(request.slug())) {
            throw new ConflictException("Person slug already exists: " + request.slug());
        }
        Person person = mapper.toEntity(request);
        person = people.save(person);
        if (portrait != null && !portrait.isEmpty()) {
            savePortrait(person, portrait);
        }
        return mapper.toResponse(person);
    }

    @Transactional
    public PersonResponse update(Long id, PersonRequest request, MultipartFile portrait) {
        Person person = require(id);
        if (!person.getSlug().equals(request.slug()) && people.existsBySlug(request.slug())) {
            throw new ConflictException("Person slug already exists: " + request.slug());
        }
        mapper.copy(request, person);
        person = people.save(person);
        if (portrait != null && !portrait.isEmpty()) {
            for (PersonImage old : personImages.findByPersonIdAndRole(id, ProfileImageRole.PORTRAIT)) {
                personImages.delete(old);
                deleteMedia(old.getMediaObject());
            }
            savePortrait(person, portrait);
        }
        return mapper.toResponse(person);
    }

    @Transactional
    public void delete(Long id) {
        Person person = require(id);
        List<MediaObject> files = new ArrayList<>();
        for (PersonImage image : personImages.findByPersonIdOrderBySortOrderAsc(id)) {
            files.add(image.getMediaObject());
        }
        people.delete(person);
        files.forEach(this::deleteMedia);
    }

    /** Загружает портрет в MinIO и прикрепляет его к человеку как основное фото. */
    private void savePortrait(Person person, MultipartFile portrait) {
        MediaObject media = mediaObjects.save(storage.upload(portrait));
        PersonImage image = new PersonImage();
        image.setPerson(person);
        image.setMediaObject(media);
        image.setRole(ProfileImageRole.PORTRAIT);
        image.setAltText(person.getFullName());
        image.setSortOrder(0);
        image.setPrimary(true);
        personImages.save(image);
    }

    private void deleteMedia(MediaObject media) {
        if (media == null) {
            return;
        }
        storage.delete(media);
        mediaObjects.delete(media);
    }

    private Person require(Long id) {
        return NotFoundException.require(people.findById(id), "Person", id);
    }
}
