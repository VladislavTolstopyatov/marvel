package com.example.marvel.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "mcu_phases")
@Getter
@Setter
@NoArgsConstructor
@ToString(onlyExplicitlyIncluded = true, callSuper = true)
public class McuPhase extends BaseEntity {

    @ToString.Include
    @Column(nullable = false, unique = true)
    private String name;

    @Column(name = "sort_order", nullable = false, unique = true)
    private Integer sortOrder;

    @OneToMany(mappedBy = "phase")
    private List<Movie> movies = new ArrayList<>();
}
