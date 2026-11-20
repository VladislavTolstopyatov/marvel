package com.example.marvel.service;

import com.example.marvel.dto.MovieImageRequest;
import com.example.marvel.dto.MovieImageResponse;
import com.example.marvel.entity.MediaObject;
import com.example.marvel.entity.Movie;
import com.example.marvel.entity.MovieImage;
import com.example.marvel.entity.MovieImageRole;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.MovieImageMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.MovieImageRepository;
import com.example.marvel.repository.MovieRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MovieImageService {

    private final MovieImageRepository images;
    private final MovieRepository movies;
    private final MediaObjectRepository mediaObjects;
    private final MovieImageMapper mapper;
    private final MediaStorageService storage;

    public List<MovieImageResponse> findByMovie(Long movieId) {
        return images.findByMovieIdOrderBySortOrderAsc(movieId).stream().map(mapper::toResponse).toList();
    }

    public MovieImageResponse findPrimary(Long movieId, MovieImageRole role) {
        return mapper.toResponse(NotFoundException.require(
                images.findByMovieIdAndRoleAndPrimaryTrue(movieId, role),
                "Primary image",
                movieId + "/" + role
        ));
    }

    public MovieImageResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public MovieImageResponse create(MovieImageRequest request, MultipartFile file) {
        MovieImage image = new MovieImage();
        apply(request, image);
        if (file != null && !file.isEmpty()) {
            // файл прикреплён к request — загружаем его вместо указания mediaObjectId
            image.setMediaObject(mediaObjects.save(storage.upload(file)));
        }
        return mapper.toResponse(images.save(image));
    }

    @Transactional
    public MovieImageResponse update(Long id, MovieImageRequest request, MultipartFile file) {
        MovieImage image = require(id);
        apply(request, image);
        if (file != null && !file.isEmpty()) {
            deleteMedia(image.getMediaObject());
            image.setMediaObject(mediaObjects.save(storage.upload(file)));
        }
        return mapper.toResponse(images.save(image));
    }

    @Transactional
    public void delete(Long id) {
        MovieImage image = require(id);
        MediaObject media = image.getMediaObject();
        images.delete(image);
        deleteMedia(media);
    }

    private MovieImage apply(MovieImageRequest request, MovieImage image) {
        image.setMovie(movie(request.movieId()));
        image.setMediaObject(media(request.mediaObjectId()));
        image.setRole(mapper.roleOrDefault(request.role()));
        image.setAltText(request.altText());
        image.setSortOrder(mapper.sortOrder(request.sortOrder()));
        image.setPrimary(request.primary());
        return image;
    }

    private void deleteMedia(MediaObject media) {
        if (media == null) {
            return;
        }
        storage.delete(media);
        mediaObjects.delete(media);
    }

    private MovieImage require(Long id) {
        return NotFoundException.require(images.findById(id), "Movie image", id);
    }

    private Movie movie(Long id) {
        return NotFoundException.require(movies.findById(id), "Movie", id);
    }

    private MediaObject media(Long id) {
        return id == null ? null : NotFoundException.require(mediaObjects.findById(id), "Media", id);
    }
}
