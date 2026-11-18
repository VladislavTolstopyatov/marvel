package com.example.marvel.dto;

public record MovieCastResponse(Long id, Long movieId, Long personId, Long characterId, Integer billingOrder) {
}
