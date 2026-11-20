package com.example.marvel.service;

import com.example.marvel.dto.PersonImageRequest;
import com.example.marvel.dto.PersonImageResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Person;
import com.example.marvel.entity.PersonImage;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.PersonImageMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.PersonImageRepository;
import com.example.marvel.repository.PersonRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PersonImageService {

    private final PersonImageRepository images;
    private final PersonRepository people;
    private final MediaObjectRepository mediaObjects;
    private final PersonImageMapper mapper;
    private final MediaStorageService storage;

    public List<PersonImageResponse> findByPerson(Long personId) {
        return images.findByPersonIdOrderBySortOrderAsc(personId).stream().map(mapper::toResponse).toList();
    }

    public PersonImageResponse findPrimary(Long personId) {
        return mapper.toResponse(NotFoundException.require(
                images.findByPersonIdAndPrimaryTrue(personId),
                "Primary portrait",
                personId
        ));
    }

    public PersonImageResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public PersonImageResponse create(PersonImageRequest request, MultipartFile file) {
        PersonImage image = new PersonImage();
        apply(request, image);
        if (file != null && !file.isEmpty()) {
            image.setMediaObject(mediaObjects.save(storage.upload(file)));
        }
        return mapper.toResponse(images.save(image));
    }

    @Transactional
    public PersonImageResponse update(Long id, PersonImageRequest request, MultipartFile file) {
        PersonImage image = require(id);
        apply(request, image);
        if (file != null && !file.isEmpty()) {
            deleteMedia(image.getMediaObject());
            image.setMediaObject(mediaObjects.save(storage.upload(file)));
        }
        return mapper.toResponse(images.save(image));
    }

    @Transactional
    public void delete(Long id) {
        PersonImage image = require(id);
        MediaObject media = image.getMediaObject();
        images.delete(image);
        deleteMedia(media);
    }

    private PersonImage apply(PersonImageRequest request, PersonImage image) {
        image.setPerson(person(request.personId()));
        image.setMediaObject(media(request.mediaObjectId()));
        image.setRole(mapper.roleOrDefault(request.role()));
        image.setAltText(request.altText());
        image.setSortOrder(mapper.sortOrder(request.sortOrder()));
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

    private PersonImage require(Long id) {
        return NotFoundException.require(images.findById(id), "Person image", id);
    }

    private Person person(Long id) {
        return NotFoundException.require(people.findById(id), "Person", id);
    }

    private MediaObject media(Long id) {
        return id == null ? null : NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
