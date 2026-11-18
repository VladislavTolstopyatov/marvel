package com.example.marvel.dto;

public record MovieCrewResponse(Long id, Long movieId, Long personId, Long crewRoleId, Integer creditOrder) {
}
