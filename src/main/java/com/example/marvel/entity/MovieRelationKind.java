package com.example.marvel.entity;

import jakarta.persistence.EnumeratedValue;

public enum MovieRelationKind {
    SEQUEL("sequel"),
    PREQUEL("prequel"),
    SPIN_OFF("spin_off");

    @EnumeratedValue
    private final String code;

    MovieRelationKind(String code) {
        this.code = code;
    }

    public String code() {
        return code;
    }
}
