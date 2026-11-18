package com.example.marvel.service;

import com.example.marvel.dto.PersonRequest;
import com.example.marvel.dto.PersonResponse;
import com.example.marvel.entity.Person;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.PersonMapper;
import com.example.marvel.repository.PersonRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PersonService {

    private final PersonRepository people;
    private final PersonMapper mapper;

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
    public PersonResponse create(PersonRequest request) {
        if (people.existsBySlug(request.slug())) {
            throw new ConflictException("Person slug already exists: " + request.slug());
        }
        return mapper.toResponse(people.save(mapper.toEntity(request)));
    }

    @Transactional
    public PersonResponse update(Long id, PersonRequest request) {
        Person person = require(id);
        if (!person.getSlug().equals(request.slug()) && people.existsBySlug(request.slug())) {
            throw new ConflictException("Person slug already exists: " + request.slug());
        }
        mapper.copy(request, person);
        return mapper.toResponse(people.save(person));
    }

    @Transactional
    public void delete(Long id) {
        people.delete(require(id));
    }

    private Person require(Long id) {
        return NotFoundException.require(people.findById(id), "Person", id);
    }
}
