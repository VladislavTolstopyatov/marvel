package com.example.marvel.dto;

public record MovieCrewRequest(Long movieId, Long personId, Long crewRoleId, Integer creditOrder) {
}
