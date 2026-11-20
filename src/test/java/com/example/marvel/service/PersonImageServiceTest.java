package com.example.marvel.service;

import com.example.marvel.dto.PersonImageRequest;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Person;
import com.example.marvel.entity.PersonImage;
import com.example.marvel.entity.ProfileImageRole;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.PersonImageMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.PersonImageRepository;
import com.example.marvel.repository.PersonRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PersonImageServiceTest {

    @Mock
    private PersonImageRepository images;

    @Mock
    private PersonRepository people;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private MediaStorageService storage;

    private PersonImageService service;

    @BeforeEach
    void setUp() {
        service = new PersonImageService(images, people, mediaObjects, new PersonImageMapper(), storage);
    }

    @Test
    void reportsMissingPrimaryPortrait() {
        when(images.findByPersonIdAndPrimaryTrue(1L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.findPrimary(1L));
    }

    @Test
    void defaultsPortraitRole() {
        when(people.findById(1L)).thenReturn(Optional.of(person()));
        when(mediaObjects.findById(2L)).thenReturn(Optional.of(media()));
        when(images.save(org.mockito.ArgumentMatchers.any(PersonImage.class))).thenAnswer(invocation -> invocation.getArgument(0));

        service.create(new PersonImageRequest(1L, 2L, null, "portrait", 3, true), null);

        ArgumentCaptor<PersonImage> saved = ArgumentCaptor.forClass(PersonImage.class);
        verify(images).save(saved.capture());
        assertEquals(ProfileImageRole.PORTRAIT, saved.getValue().getRole());
        assertEquals(3, saved.getValue().getSortOrder());
    }

    private Person person() {
        Person person = new Person();
        person.setId(1L);
        return person;
    }

    private MediaObject media() {
        MediaObject media = new MediaObject();
        media.setId(2L);
        return media;
    }
}
