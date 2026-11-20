package com.example.marvel.repository;

import com.example.marvel.entity.Person;
import com.example.marvel.entity.PersonImage;
import com.example.marvel.entity.ProfileImageRole;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class PersonImageRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private PersonImageRepository images;

    @Autowired
    private PersonRepository people;

    @Autowired
    private MediaObjectRepository mediaObjects;

    @Test
    void findsPortraitAndGalleryOfPerson() {
        Person person = people.save(CatalogFixtures.person("t-robert-downey-jr", "Robert Downey Jr."));
        images.save(image(person, "people/1/gallery.webp", ProfileImageRole.GALLERY, 1, false));
        PersonImage portrait = images.save(image(person, "people/1/portrait.webp", ProfileImageRole.PORTRAIT, 0, true));

        assertThat(images.findByPersonIdOrderBySortOrderAsc(person.getId())).hasSize(2);
        assertThat(images.findByPersonIdAndPrimaryTrue(person.getId())).contains(portrait);
    }

    @Test
    void adminCanDeletePersonImage() {
        Person person = people.save(CatalogFixtures.person("t-robert-downey-jr", "Robert Downey Jr."));
        PersonImage portrait = images.save(image(person, "people/1/portrait.webp", ProfileImageRole.PORTRAIT, 0, true));

        images.deleteById(portrait.getId());

        assertThat(images.findByPersonIdOrderBySortOrderAsc(person.getId())).isEmpty();
    }

    private PersonImage image(Person person, String key, ProfileImageRole role, int sortOrder, boolean primary) {
        PersonImage image = new PersonImage();
        image.setPerson(person);
        image.setMediaObject(mediaObjects.save(CatalogFixtures.media(key, "image/webp")));
        image.setRole(role);
        image.setSortOrder(sortOrder);
        image.setPrimary(primary);
        return image;
    }
}
