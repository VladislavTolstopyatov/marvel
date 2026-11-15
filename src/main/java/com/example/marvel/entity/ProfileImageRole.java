package com.example.marvel.entity;

import jakarta.persistence.EnumeratedValue;

public enum ProfileImageRole {
    PORTRAIT("portrait"),
    GALLERY("gallery");

    @EnumeratedValue
    private final String code;

    ProfileImageRole(String code) {
        this.code = code;
    }

    public String code() {
        return code;
    }
}
