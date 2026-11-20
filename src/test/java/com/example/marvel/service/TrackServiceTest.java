package com.example.marvel.service;

import com.example.marvel.dto.TrackRequest;
import com.example.marvel.entity.Soundtrack;
import com.example.marvel.entity.Track;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.TrackMapper;
import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.repository.SoundtrackRepository;
import com.example.marvel.repository.TrackRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TrackServiceTest {

    @Mock
    private TrackRepository tracks;

    @Mock
    private SoundtrackRepository soundtracks;

    @Mock
    private MediaObjectRepository mediaObjects;

    @Mock
    private MediaStorageService storage;

    private TrackService service;

    @BeforeEach
    void setUp() {
        service = new TrackService(tracks, soundtracks, mediaObjects, new TrackMapper(), storage);
    }

    @Test
    void listsTracksByNumber() {
        when(tracks.findBySoundtrackIdOrderByTrackNumberAsc(4L)).thenReturn(List.of(track()));

        assertEquals(1, service.findBySoundtrack(4L).get(0).trackNumber());
    }

    @Test
    void createsTrackWithoutAudio() {
        when(soundtracks.findById(4L)).thenReturn(Optional.of(soundtrack()));
        when(tracks.save(any(Track.class))).thenAnswer(invocation -> {
            Track saved = invocation.getArgument(0);
            saved.setId(6L);
            return saved;
        });

        var response = service.create(new TrackRequest(4L, "Iron Man", 1, new BigDecimal("180.5"), "Ramin Djawadi", null), null);

        assertEquals(6L, response.id());
        assertNull(response.audioMediaId());
    }

    @Test
    void reportsMissingSoundtrack() {
        when(soundtracks.findById(9L)).thenReturn(Optional.empty());

        assertThrows(NotFoundException.class, () -> service.create(new TrackRequest(9L, "Iron Man", 1, null, null, null), null));
    }

    private Soundtrack soundtrack() {
        Soundtrack soundtrack = new Soundtrack();
        soundtrack.setId(4L);
        return soundtrack;
    }

    private Track track() {
        Track track = new Track();
        track.setId(6L);
        track.setSoundtrack(soundtrack());
        track.setTitle("Iron Man");
        track.setTrackNumber(1);
        return track;
    }
}
