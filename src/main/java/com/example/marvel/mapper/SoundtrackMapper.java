package com.example.marvel.mapper;

import com.example.marvel.dto.SoundtrackResponse;
import com.example.marvel.entity.Soundtrack;
import org.springframework.stereotype.Component;

@Component
public class SoundtrackMapper {

    public SoundtrackResponse toResponse(Soundtrack soundtrack) {
        return new SoundtrackResponse(
                soundtrack.getId(),
                soundtrack.getMovie() == null ? null : soundtrack.getMovie().getId(),
                soundtrack.getTitle(),
                soundtrack.getComposer() == null ? null : soundtrack.getComposer().getId(),
                soundtrack.getReleaseDate(),
                soundtrack.getCover() == null ? null : soundtrack.getCover().getId(),
                soundtrack.getCreatedAt()
        );
    }
}
