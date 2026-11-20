package com.example.marvel.service;

import com.example.marvel.dto.PersonRequest;
import com.example.marvel.entity.Person;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.PersonMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.PersonImageRepository;
import com.example.marvel.repository.PersonRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PersonServiceTest {

    @Mock
    private PersonRepository people;

    @Mock
    private MediaStorageService storage;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private PersonImageRepository personImages;

    private PersonService service;

    @BeforeEach
    void setUp() {
        service = new PersonService(people, new PersonMapper(), storage, mediaObjects, personImages);
    }

    @Test
    void listsAndFindsBySlug() {
        Person person = person(1L, "robert-downey-jr");
        when(people.findAllByOrderByFullNameAsc()).thenReturn(List.of(person));
        when(people.findBySlug("robert-downey-jr")).thenReturn(Optional.of(person));
        when(people.findBySlug("missing")).thenReturn(Optional.empty());

        assertEquals("Robert Downey Jr.", service.findAll().get(0).fullName());
        assertEquals(1L, service.findBySlug("robert-downey-jr").id());
        assertThrows(NotFoundException.class, () -> service.findBySlug("missing"));
    }

    @Test
    void rejectsDuplicateSlug() {
        when(people.existsBySlug("robert-downey-jr")).thenReturn(true);

        assertThrows(ConflictException.class, () -> service.create(request("robert-downey-jr"), null));
    }

    @Test
    void updatesNameWhenSlugStays() {
        Person person = person(1L, "robert-downey-jr");
        when(people.findById(1L)).thenReturn(Optional.of(person));
        when(people.save(any(Person.class))).thenAnswer(invocation -> invocation.getArgument(0));

        assertEquals("RDJ", service.update(1L, new PersonRequest("robert-downey-jr", "RDJ", null, null, null, null), null).fullName());
    }

    private PersonRequest request(String slug) {
        return new PersonRequest(slug, "Robert Downey Jr.", null, null, null, null);
    }

    private Person person(Long id, String slug) {
        Person person = new Person();
        person.setId(id);
        person.setSlug(slug);
        person.setFullName("Robert Downey Jr.");
        return person;
    }
}
