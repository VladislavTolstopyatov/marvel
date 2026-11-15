package com.example.marvel.entity;

import jakarta.persistence.EnumeratedValue;

public enum MovieImageRole {
    POSTER("poster"),
    BACKDROP("backdrop"),
    STILL("still"),
    LOGO("logo");

    @EnumeratedValue
    private final String code;

    MovieImageRole(String code) {
        this.code = code;
    }

    public String code() {
        return code;
    }
}
