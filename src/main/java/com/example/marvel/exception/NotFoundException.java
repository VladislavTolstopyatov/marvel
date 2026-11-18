package com.example.marvel.exception;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;

import java.util.Optional;

@ResponseStatus(HttpStatus.NOT_FOUND)
public class NotFoundException extends RuntimeException {

    public NotFoundException(String message) {
        super(message);
    }

    public static <T> T require(Optional<T> value, String name, Object id) {
        return value.orElseThrow(() -> new NotFoundException(name + " not found: " + id));
    }
}
