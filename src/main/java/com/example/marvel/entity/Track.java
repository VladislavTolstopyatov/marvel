package com.example.marvel.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

import java.math.BigDecimal;

@Entity
@Table(
        name = "tracks",
        uniqueConstraints = @UniqueConstraint(columnNames = {"soundtrack_id", "track_number"})
)
@Getter
@Setter
@NoArgsConstructor
@ToString(onlyExplicitlyIncluded = true, callSuper = true)
public class Track extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "soundtrack_id", nullable = false)
    private Soundtrack soundtrack;

    @ToString.Include
    @Column(nullable = false)
    private String title;

    @Column(nullable = false)
    private Integer trackNumber;

    @Column(precision = 10, scale = 3)
    private BigDecimal durationSeconds;

    private String artistName;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "audio_media_id")
    private MediaObject audio;
}
