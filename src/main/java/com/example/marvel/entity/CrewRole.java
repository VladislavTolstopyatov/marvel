package com.example.marvel.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

@Entity
@Table(name = "crew_roles")
@Getter
@Setter
@NoArgsConstructor
@ToString(onlyExplicitlyIncluded = true, callSuper = true)
public class CrewRole extends BaseEntity {

    @ToString.Include
    @Column(nullable = false, unique = true)
    private String code;

    @ToString.Include
    @Column(nullable = false, unique = true)
    private String title;
}
