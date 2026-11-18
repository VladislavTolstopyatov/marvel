package com.example.marvel.service;

import com.example.marvel.dto.McuPhaseRequest;
import com.example.marvel.entity.McuPhase;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.McuPhaseMapper;
import com.example.marvel.repository.McuPhaseRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class McuPhaseServiceTest {

    @Mock
    private McuPhaseRepository phases;

    private McuPhaseService service;

    @BeforeEach
    void setUp() {
        service = new McuPhaseService(phases, new McuPhaseMapper());
    }

    @Test
    void listsAndFindsByName() {
        McuPhase phase = phase(1L, "Phase 1", 1);
        when(phases.findAllByOrderBySortOrderAsc()).thenReturn(List.of(phase));
        when(phases.findByName("Phase 1")).thenReturn(Optional.of(phase));
        when(phases.findByName("missing")).thenReturn(Optional.empty());

        assertEquals(1, service.findAll().get(0).sortOrder());
        assertEquals(1L, service.findByName("Phase 1").id());
        assertThrows(NotFoundException.class, () -> service.findByName("missing"));
    }

    @Test
    void createsAndUpdatesPhase() {
        when(phases.save(any(McuPhase.class))).thenAnswer(invocation -> {
            McuPhase saved = invocation.getArgument(0);
            if (saved.getId() == null) {
                saved.setId(4L);
            }
            return saved;
        });

        assertEquals(4L, service.create(new McuPhaseRequest("Phase 4", 4)).id());

        McuPhase existing = phase(4L, "Phase 4", 4);
        when(phases.findById(4L)).thenReturn(Optional.of(existing));
        assertEquals(5, service.update(4L, new McuPhaseRequest("Phase 4", 5)).sortOrder());
    }

    @Test
    void deletesExistingPhase() {
        McuPhase phase = phase(1L, "Phase 1", 1);
        when(phases.findById(1L)).thenReturn(Optional.of(phase));

        service.delete(1L);

        verify(phases).delete(phase);
    }

    private McuPhase phase(Long id, String name, int sortOrder) {
        McuPhase phase = new McuPhase();
        phase.setId(id);
        phase.setName(name);
        phase.setSortOrder(sortOrder);
        return phase;
    }
}
