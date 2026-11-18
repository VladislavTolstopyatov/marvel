package com.example.marvel.dto;

public record MovieCastRequest(Long movieId, Long personId, Long characterId, Integer billingOrder) {
}
