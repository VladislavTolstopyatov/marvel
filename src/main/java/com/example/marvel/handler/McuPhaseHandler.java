package com.example.marvel.handler;

import com.example.marvel.dto.McuPhaseRequest;
import com.example.marvel.dto.McuPhaseResponse;
import com.example.marvel.service.McuPhaseService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "Phases", description = "Фазы киновселенной")
@RestController
@RequestMapping("/api/phases")
@RequiredArgsConstructor
public class McuPhaseHandler {

    private final McuPhaseService phases;

    @Operation(summary = "Список фаз по порядку")
    @GetMapping
    public List<McuPhaseResponse> findAll() {
        return phases.findAll();
    }

    @Operation(summary = "Фаза по имени")
    @GetMapping("/by-name")
    public McuPhaseResponse findByName(@Parameter(description = "Точное имя фазы") @RequestParam String name) {
        return phases.findByName(name);
    }

    @Operation(summary = "Фаза по id")
    @GetMapping("/{id}")
    public McuPhaseResponse findById(@PathVariable Long id) {
        return phases.findById(id);
    }

    @Operation(summary = "Создать фазу")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public McuPhaseResponse create(@RequestBody McuPhaseRequest request) {
        return phases.create(request);
    }

    @Operation(summary = "Изменить фазу")
    @PutMapping("/{id}")
    public McuPhaseResponse update(@PathVariable Long id, @RequestBody McuPhaseRequest request) {
        return phases.update(id, request);
    }

    @Operation(summary = "Удалить фазу")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        phases.delete(id);
    }
}
