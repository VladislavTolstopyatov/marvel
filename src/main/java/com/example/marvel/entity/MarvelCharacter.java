package com.example.marvel.entity;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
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
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "characters")
@Getter
@Setter
@NoArgsConstructor
@ToString(onlyExplicitlyIncluded = true, callSuper = true)
public class MarvelCharacter extends BaseEntity {

    @ToString.Include
    @Column(nullable = false, unique = true)
    private String slug;

    @ToString.Include
    @Column(nullable = false)
    private String name;

    private String realName;

    private String biography;

    private String species;

    private String firstAppearance;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(nullable = false)
    private Instant updatedAt;

    @OneToMany(mappedBy = "character", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<CharacterAlias> aliases = new ArrayList<>();

    @OneToMany(mappedBy = "character")
    private List<MovieCast> appearances = new ArrayList<>();

    @OneToMany(mappedBy = "character", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder asc")
    private List<CharacterImage> images = new ArrayList<>();

    @OneToMany(mappedBy = "character", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<CharacterRelation> relations = new ArrayList<>();

    public void addAlias(CharacterAlias alias) {
        aliases.add(alias);
        alias.setCharacter(this);
    }

    public void removeAlias(CharacterAlias alias) {
        aliases.remove(alias);
        alias.setCharacter(null);
    }

    public void addImage(CharacterImage image) {
        images.add(image);
        image.setCharacter(this);
    }

    public void removeImage(CharacterImage image) {
        images.remove(image);
        image.setCharacter(null);
    }

    public void addRelation(CharacterRelation relation) {
        relations.add(relation);
        relation.setCharacter(this);
    }

    public void removeRelation(CharacterRelation relation) {
        relations.remove(relation);
        relation.setCharacter(null);
    }
}
