package com.example.marvel.handler;

import com.example.marvel.dto.CrewRoleRequest;
import com.example.marvel.dto.CrewRoleResponse;
import com.example.marvel.service.CrewRoleService;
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
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "Crew roles", description = "Должности съёмочной группы")
@RestController
@RequestMapping("/api/crew-roles")
@RequiredArgsConstructor
public class CrewRoleHandler {

    private final CrewRoleService crewRoles;

    @Operation(summary = "Список должностей")
    @GetMapping
    public List<CrewRoleResponse> findAll() {
        return crewRoles.findAll();
    }

    @Operation(summary = "Должность по коду")
    @GetMapping("/by-code/{code}")
    public CrewRoleResponse findByCode(@Parameter(description = "Код должности, например director") @PathVariable String code) {
        return crewRoles.findByCode(code);
    }

    @Operation(summary = "Должность по id")
    @GetMapping("/{id}")
    public CrewRoleResponse findById(@PathVariable Long id) {
        return crewRoles.findById(id);
    }

    @Operation(summary = "Создать должность")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CrewRoleResponse create(@RequestBody CrewRoleRequest request) {
        return crewRoles.create(request);
    }

    @Operation(summary = "Изменить должность")
    @PutMapping("/{id}")
    public CrewRoleResponse update(@PathVariable Long id, @RequestBody CrewRoleRequest request) {
        return crewRoles.update(id, request);
    }

    @Operation(summary = "Удалить должность")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        crewRoles.delete(id);
    }
}
