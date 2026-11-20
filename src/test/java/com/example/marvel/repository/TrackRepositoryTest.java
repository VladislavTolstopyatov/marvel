package com.example.marvel.repository;

import com.example.marvel.entity.Movie;
import com.example.marvel.entity.Soundtrack;
import com.example.marvel.entity.Track;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class TrackRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private TrackRepository tracks;

    @Autowired
    private SoundtrackRepository soundtracks;

    @Autowired
    private MovieRepository movies;

    @Autowired
    private MediaObjectRepository mediaObjects;

    @Test
    void listsTracksInAlbumOrder() {
        Soundtrack score = soundtrack();
        tracks.save(track(score, 2, "Iron Man"));
        tracks.save(track(score, 1, "Driving with the Top Down"));

        assertThat(tracks.findBySoundtrackIdOrderByTrackNumberAsc(score.getId()))
                .extracting(Track::getTrackNumber)
                .containsExactly(1, 2);
    }

    @Test
    void adminCanDeleteTrack() {
        Soundtrack score = soundtrack();
        Track opening = tracks.save(track(score, 1, "Driving with the Top Down"));

        tracks.deleteById(opening.getId());

        assertThat(tracks.findBySoundtrackIdOrderByTrackNumberAsc(score.getId())).isEmpty();
    }

    private Soundtrack soundtrack() {
        Movie movie = movies.save(CatalogFixtures.movie("t-iron-man", "Iron Man", LocalDate.of(2008, 5, 2), 1));
        Soundtrack soundtrack = new Soundtrack();
        soundtrack.setMovie(movie);
        soundtrack.setTitle("Score");
        return soundtracks.save(soundtrack);
    }

    private Track track(Soundtrack soundtrack, int number, String title) {
        Track track = new Track();
        track.setSoundtrack(soundtrack);
        track.setTrackNumber(number);
        track.setTitle(title);
        track.setAudio(mediaObjects.save(CatalogFixtures.media("soundtracks/1/" + number + ".mp3", "audio/mpeg")));
        return track;
    }
}
