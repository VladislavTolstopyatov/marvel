package com.example.marvel.service;

import com.example.marvel.dto.MovieCastRequest;
import com.example.marvel.dto.MovieCastResponse;
import com.example.marvel.entity.MarvelCharacter;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieCast;
import com.example.marvel.entity.Person;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieCastMapper;
import com.example.marvel.repository.MarvelCharacterRepository;
import com.example.marvel.repository.MovieCastRepository;
import com.example.marvel.repository.MovieRepository;
import com.example.marvel.repository.PersonRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MovieCastService {

    private final MovieCastRepository cast;
    private final MovieRepository movies;
    private final PersonRepository people;
    private final MarvelCharacterRepository characters;
    private final MovieCastMapper mapper;

    public List<MovieCastResponse> findByMovie(Long movieId) {
        return map(cast.findByMovieIdOrderByBillingOrderAsc(movieId));
    }

    public List<MovieCastResponse> findByPerson(Long personId) {
        return map(cast.findByPersonId(personId));
    }

    public List<MovieCastResponse> findByCharacter(Long characterId) {
        return map(cast.findByCharacterId(characterId));
    }

    public MovieCastResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public MovieCastResponse create(MovieCastRequest request) {
        return mapper.toResponse(cast.save(apply(request, new MovieCast())));
    }

    @Transactional
    public MovieCastResponse update(Long id, MovieCastRequest request) {
        return mapper.toResponse(cast.save(apply(request, require(id))));
    }

    @Transactional
    public void delete(Long id) {
        cast.delete(require(id));
    }

    private MovieCast apply(MovieCastRequest request, MovieCast member) {
        if (request.personId() == null && request.characterId() == null) {
            throw new IllegalArgumentException("Cast entry needs a person or a character");
        }
        member.setMovie(movie(request.movieId()));
        member.setPerson(person(request.personId()));
        member.setCharacter(character(request.characterId()));
        member.setBillingOrder(request.billingOrder());
        return member;
    }

    private List<MovieCastResponse> map(List<MovieCast> found) {
        return found.stream().map(mapper::toResponse).toList();
    }

    private MovieCast require(Long id) {
        return NotFoundException.require(cast.findById(id), "Cast", id);
    }

    private Movie movie(Long id) {
        return NotFoundException.require(movies.findById(id), "Movie", id);
    }

    private Person person(Long id) {
        return id == null ? null : NotFoundException.require(people.findById(id), "Person", id);
    }

    private MarvelCharacter character(Long id) {
        return id == null ? null : NotFoundException.require(characters.findById(id), "Character", id);
    }
}
