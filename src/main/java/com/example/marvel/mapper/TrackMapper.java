package com.example.marvel.mapper;

import com.example.marvel.dto.TrackResponse;
import com.example.marvel.entity.Track;
import org.springframework.stereotype.Component;

@Component
public class TrackMapper {

    public TrackResponse toResponse(Track track) {
        return new TrackResponse(
                track.getId(),
                track.getSoundtrack() == null ? null : track.getSoundtrack().getId(),
                track.getTitle(),
                track.getTrackNumber(),
                track.getDurationSeconds(),
                track.getArtistName(),
                track.getAudio() == null ? null : track.getAudio().getId()
        );
    }
}
