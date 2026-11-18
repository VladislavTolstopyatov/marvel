package com.example.marvel.dto;

import java.time.LocalDate;

public record SoundtrackRequest(
        Long movieId,
        String title,
        Long composerId,
        LocalDate releaseDate,
        Long coverMediaId
) {
}
