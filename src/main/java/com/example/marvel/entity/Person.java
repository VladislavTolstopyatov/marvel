package com.example.marvel.entity;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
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
import java.util.List;

@Entity
@Table(name = "people")
@Getter
@Setter
@NoArgsConstructor
@ToString(onlyExplicitlyIncluded = true, callSuper = true)
public class Person extends BaseEntity {

    @ToString.Include
    @Column(nullable = false, unique = true)
    private String slug;

    @ToString.Include
    @Column(name = "full_name", nullable = false)
    private String fullName;

    private String biography;

    private LocalDate birthDate;

    private LocalDate deathDate;

    private String birthPlace;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(nullable = false)
    private Instant updatedAt;

    @OneToMany(mappedBy = "person")
    private List<MovieCast> roles = new ArrayList<>();

    @OneToMany(mappedBy = "person")
    private List<MovieCrew> credits = new ArrayList<>();

    @OneToMany(mappedBy = "composer")
    private List<Soundtrack> composedSoundtracks = new ArrayList<>();

    @OneToMany(mappedBy = "person", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder asc")
    private List<PersonImage> images = new ArrayList<>();

    public void addImage(PersonImage image) {
        images.add(image);
        image.setPerson(this);
    }

    public void removeImage(PersonImage image) {
        images.remove(image);
        image.setPerson(null);
    }
}
