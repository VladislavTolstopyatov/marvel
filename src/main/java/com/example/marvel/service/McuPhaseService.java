package com.example.marvel.service;

import com.example.marvel.dto.McuPhaseRequest;
import com.example.marvel.dto.McuPhaseResponse;
import com.example.marvel.entity.McuPhase;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.McuPhaseMapper;
import com.example.marvel.repository.McuPhaseRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class McuPhaseService {

    private final McuPhaseRepository phases;
    private final McuPhaseMapper mapper;

    public List<McuPhaseResponse> findAll() {
        return phases.findAllByOrderBySortOrderAsc().stream().map(mapper::toResponse).toList();
    }

    public McuPhaseResponse findByName(String name) {
        return mapper.toResponse(NotFoundException.require(phases.findByName(name), "Phase", name));
    }

    public McuPhaseResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public McuPhaseResponse create(McuPhaseRequest request) {
        return mapper.toResponse(phases.save(mapper.toEntity(request)));
    }

    @Transactional
    public McuPhaseResponse update(Long id, McuPhaseRequest request) {
        McuPhase phase = require(id);
        mapper.copy(request, phase);
        return mapper.toResponse(phases.save(phase));
    }

    @Transactional
    public void delete(Long id) {
        phases.delete(require(id));
    }

    private McuPhase require(Long id) {
        return NotFoundException.require(phases.findById(id), "Phase", id);
    }
}
