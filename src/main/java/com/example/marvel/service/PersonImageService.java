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

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PersonImageService {

    private final PersonImageRepository images;
    private final PersonRepository people;
    private final MediaObjectRepository mediaObjects;
    private final PersonImageMapper mapper;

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
    public PersonImageResponse create(PersonImageRequest request) {
        return mapper.toResponse(images.save(apply(request, new PersonImage())));
    }

    @Transactional
    public PersonImageResponse update(Long id, PersonImageRequest request) {
        return mapper.toResponse(images.save(apply(request, require(id))));
    }

    @Transactional
    public void delete(Long id) {
        images.delete(require(id));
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

    private PersonImage require(Long id) {
        return NotFoundException.require(images.findById(id), "Person image", id);
    }

    private Person person(Long id) {
        return NotFoundException.require(people.findById(id), "Person", id);
    }

    private MediaObject media(Long id) {
        return NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
