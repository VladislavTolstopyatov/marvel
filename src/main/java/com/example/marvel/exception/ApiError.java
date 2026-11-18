package com.example.marvel.exception;

import io.swagger.v3.oas.annotations.media.Schema;

@Schema(name = "ApiError", description = "Тело ошибки API")
public record ApiError(
        @Schema(example = "404") int status,
        @Schema(example = "Not Found") String error,
        @Schema(example = "Movie not found: 9") String message
) {
}
