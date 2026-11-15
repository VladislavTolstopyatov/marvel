package com.example.marvel.entity;

import jakarta.persistence.EnumeratedValue;

public enum CharacterRelationKind {
    ALLY("ally"),
    ENEMY("enemy"),
    FAMILY("family"),
    ROMANTIC("romantic"),
    MENTOR("mentor");

    @EnumeratedValue
    private final String code;

    CharacterRelationKind(String code) {
        this.code = code;
    }

    public String code() {
        return code;
    }
}
