package com.example.marvel.repository;

import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.Person;

import java.time.LocalDate;

final class CatalogFixtures {

    private CatalogFixtures() {
    }

    static Movie movie(String slug, String title, LocalDate releaseDate, Integer chronologyOrder) {
        Movie movie = new Movie();
        movie.setSlug(slug);
        movie.setTitle(title);
        movie.setReleaseDate(releaseDate);
        movie.setChronologyOrder(chronologyOrder);
        return movie;
    }

    static Person person(String slug, String fullName) {
        Person person = new Person();
        person.setSlug(slug);
        person.setFullName(fullName);
        return person;
    }

    static MarvelCharacter character(String slug, String name) {
        MarvelCharacter character = new MarvelCharacter();
        character.setSlug(slug);
        character.setName(name);
        return character;
    }

    static MediaObject media(String objectKey, String mimeType) {
        MediaObject media = new MediaObject();
        media.setBucket("marvel-media");
        media.setObjectKey(objectKey);
        media.setMimeType(mimeType);
        media.setSizeBytes(128L);
        return media;
    }
}
