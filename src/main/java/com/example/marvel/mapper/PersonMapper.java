package com.example.marvel.mapper;

import com.example.marvel.dto.PersonRequest;
import com.example.marvel.dto.PersonResponse;
import com.example.marvel.entity.Person;
import org.springframework.stereotype.Component;

@Component
public class PersonMapper {

    public PersonResponse toResponse(Person person) {
        return new PersonResponse(
                person.getId(),
                person.getSlug(),
                person.getFullName(),
                person.getBiography(),
                person.getBirthDate(),
                person.getDeathDate(),
                person.getBirthPlace(),
                person.getCreatedAt(),
                person.getUpdatedAt()
        );
    }

    public Person toEntity(PersonRequest request) {
        Person person = new Person();
        copy(request, person);
        return person;
    }

    public void copy(PersonRequest request, Person person) {
        person.setSlug(request.slug());
        person.setFullName(request.fullName());
        person.setBiography(request.biography());
        person.setBirthDate(request.birthDate());
        person.setDeathDate(request.deathDate());
        person.setBirthPlace(request.birthPlace());
    }
}
