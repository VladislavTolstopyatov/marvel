package com.example.marvel.entity;

import jakarta.persistence.EnumeratedValue;

public enum MovieStatus {
    ANNOUNCED("announced"),
    IN_PRODUCTION("in_production"),
    POST_PRODUCTION("post_production"),
    RELEASED("released");

    @EnumeratedValue
    private final String code;

    MovieStatus(String code) {
        this.code = code;
    }

    public String code() {
        return code;
    }
}
