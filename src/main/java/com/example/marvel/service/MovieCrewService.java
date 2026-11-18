package com.example.marvel.service;

import com.example.marvel.dto.MovieCrewRequest;
import com.example.marvel.dto.MovieCrewResponse;
import com.example.marvel.entity.CrewRole;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieCrew;
import com.example.marvel.entity.Person;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieCrewMapper;
import com.example.marvel.repository.CrewRoleRepository;
import com.example.marvel.repository.MovieCrewRepository;
import com.example.marvel.repository.MovieRepository;
import com.example.marvel.repository.PersonRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MovieCrewService {

    private final MovieCrewRepository crew;
    private final MovieRepository movies;
    private final PersonRepository people;
    private final CrewRoleRepository roles;
    private final MovieCrewMapper mapper;

    public List<MovieCrewResponse> findByMovie(Long movieId) {
        return map(crew.findByMovieIdOrderByCreditOrderAsc(movieId));
    }

    public List<MovieCrewResponse> findByPerson(Long personId) {
        return map(crew.findByPersonId(personId));
    }

    public MovieCrewResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public MovieCrewResponse create(MovieCrewRequest request) {
        return mapper.toResponse(crew.save(apply(request, new MovieCrew())));
    }

    @Transactional
    public MovieCrewResponse update(Long id, MovieCrewRequest request) {
        return mapper.toResponse(crew.save(apply(request, require(id))));
    }

    @Transactional
    public void delete(Long id) {
        crew.delete(require(id));
    }

    private MovieCrew apply(MovieCrewRequest request, MovieCrew credit) {
        credit.setMovie(movie(request.movieId()));
        credit.setPerson(person(request.personId()));
        credit.setCrewRole(role(request.crewRoleId()));
        credit.setCreditOrder(request.creditOrder());
        return credit;
    }

    private List<MovieCrewResponse> map(List<MovieCrew> found) {
        return found.stream().map(mapper::toResponse).toList();
    }

    private MovieCrew require(Long id) {
        return NotFoundException.require(crew.findById(id), "Crew credit", id);
    }

    private Movie movie(Long id) {
        return NotFoundException.require(movies.findById(id), "Movie", id);
    }

    private Person person(Long id) {
        return NotFoundException.require(people.findById(id), "Person", id);
    }

    private CrewRole role(Long id) {
        return NotFoundException.require(roles.findById(id), "Crew role", id);
    }
}
