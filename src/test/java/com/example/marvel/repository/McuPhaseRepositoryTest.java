package com.example.marvel.repository;

import com.example.marvel.entity.McuPhase;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class McuPhaseRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private McuPhaseRepository phases;

    @Test
    void findsSeededPhasesInTimelineOrder() {
        assertThat(phases.findByName("Phase 1")).isPresent();
        assertThat(phases.findAllByOrderBySortOrderAsc())
                .extracting(McuPhase::getName)
                .containsExactly("Phase 1", "Phase 2", "Phase 3", "Phase 4", "Phase 5", "Phase 6");
    }

    @Test
    void adminCanAddAndDeletePhase() {
        McuPhase phase = new McuPhase();
        phase.setName("Phase 7");
        phase.setSortOrder(7);
        Long id = phases.save(phase).getId();

        phases.deleteById(id);

        assertThat(phases.findById(id)).isEmpty();
    }
}
