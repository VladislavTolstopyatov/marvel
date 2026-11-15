package com.example.marvel.entity;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Entity
@Table(name = "movies")
@Getter
@Setter
@NoArgsConstructor
@ToString(onlyExplicitlyIncluded = true, callSuper = true)
public class Movie extends BaseEntity {

    @ToString.Include
    @Column(nullable = false, unique = true)
    private String slug;

    @ToString.Include
    @Column(nullable = false)
    private String title;

    private String originalTitle;

    private String tagline;

    private String synopsis;

    private LocalDate releaseDate;

    private Integer runtimeMinutes;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private MovieStatus status = MovieStatus.ANNOUNCED;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "phase_id")
    private McuPhase phase;

    private String trailerUrl;

    /** Место во вселенской хронологии. Дата выхода хранится отдельно в releaseDate. */
    private Integer chronologyOrder;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(nullable = false)
    private Instant updatedAt;

    @ManyToMany
    @JoinTable(
            name = "movie_genres",
            joinColumns = @JoinColumn(name = "movie_id"),
            inverseJoinColumns = @JoinColumn(name = "genre_id")
    )
    private Set<Genre> genres = new HashSet<>();

    @OneToMany(mappedBy = "movie", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("billingOrder asc")
    private List<MovieCast> cast = new ArrayList<>();

    @OneToMany(mappedBy = "movie", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("creditOrder asc")
    private List<MovieCrew> crew = new ArrayList<>();

    @OneToMany(mappedBy = "movie", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder asc")
    private List<MovieImage> images = new ArrayList<>();

    @OneToMany(mappedBy = "movie", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Soundtrack> soundtracks = new ArrayList<>();

    @OneToMany(mappedBy = "movie", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder asc")
    private List<MovieFact> facts = new ArrayList<>();

    @OneToMany(mappedBy = "movie", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<MovieRelation> outgoingRelations = new ArrayList<>();

    public void addGenre(Genre genre) {
        genres.add(genre);
        genre.getMovies().add(this);
    }

    public void removeGenre(Genre genre) {
        genres.remove(genre);
        genre.getMovies().remove(this);
    }

    public void addCast(MovieCast member) {
        cast.add(member);
        member.setMovie(this);
    }

    public void removeCast(MovieCast member) {
        cast.remove(member);
        member.setMovie(null);
    }

    public void addCrew(MovieCrew credit) {
        crew.add(credit);
        credit.setMovie(this);
    }

    public void removeCrew(MovieCrew credit) {
        crew.remove(credit);
        credit.setMovie(null);
    }

    public void addImage(MovieImage image) {
        images.add(image);
        image.setMovie(this);
    }

    public void removeImage(MovieImage image) {
        images.remove(image);
        image.setMovie(null);
    }

    public void addSoundtrack(Soundtrack soundtrack) {
        soundtracks.add(soundtrack);
        soundtrack.setMovie(this);
    }

    public void removeSoundtrack(Soundtrack soundtrack) {
        soundtracks.remove(soundtrack);
        soundtrack.setMovie(null);
    }

    public void addFact(MovieFact fact) {
        facts.add(fact);
        fact.setMovie(this);
    }

    public void removeFact(MovieFact fact) {
        facts.remove(fact);
        fact.setMovie(null);
    }

    public void addRelation(MovieRelation relation) {
        outgoingRelations.add(relation);
        relation.setMovie(this);
    }

    public void removeRelation(MovieRelation relation) {
        outgoingRelations.remove(relation);
        relation.setMovie(null);
    }
}
