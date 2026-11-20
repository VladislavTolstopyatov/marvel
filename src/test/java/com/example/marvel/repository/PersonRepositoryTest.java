package com.example.marvel.repository;

import com.example.marvel.entity.Person;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class PersonRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private PersonRepository people;

    @Test
    void findsPeopleBySlugInNameOrder() {
        people.save(CatalogFixtures.person("t-robert-downey-jr", "Robert Downey Jr."));
        people.save(CatalogFixtures.person("t-gwyneth-paltrow", "Gwyneth Paltrow"));

        assertThat(people.existsBySlug("t-gwyneth-paltrow")).isTrue();
        assertThat(people.findAllByOrderByFullNameAsc())
                .extracting(Person::getSlug)
                .contains("t-gwyneth-paltrow", "t-robert-downey-jr");
    }

    @Test
    void adminCanDeletePerson() {
        Person person = people.save(CatalogFixtures.person("t-jon-favreau", "Jon Favreau"));

        people.deleteById(person.getId());

        assertThat(people.findBySlug("t-jon-favreau")).isEmpty();
    }
}
