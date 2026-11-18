package com.example.marvel.mapper;

import com.example.marvel.dto.McuPhaseRequest;
import com.example.marvel.dto.McuPhaseResponse;
import com.example.marvel.entity.McuPhase;
import org.springframework.stereotype.Component;

@Component
public class McuPhaseMapper {

    public McuPhaseResponse toResponse(McuPhase phase) {
        return new McuPhaseResponse(phase.getId(), phase.getName(), phase.getSortOrder());
    }

    public McuPhase toEntity(McuPhaseRequest request) {
        McuPhase phase = new McuPhase();
        copy(request, phase);
        return phase;
    }

    public void copy(McuPhaseRequest request, McuPhase phase) {
        phase.setName(request.name());
        phase.setSortOrder(request.sortOrder());
    }
}
