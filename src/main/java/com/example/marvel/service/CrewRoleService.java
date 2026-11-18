package com.example.marvel.service;

import com.example.marvel.dto.CrewRoleRequest;
import com.example.marvel.dto.CrewRoleResponse;
import com.example.marvel.entity.CrewRole;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.mapper.CrewRoleMapper;
import com.example.marvel.repository.CrewRoleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CrewRoleService {

    private final CrewRoleRepository roles;
    private final CrewRoleMapper mapper;

    public List<CrewRoleResponse> findAll() {
        return roles.findAll().stream().map(mapper::toResponse).toList();
    }

    public CrewRoleResponse findByCode(String code) {
        return mapper.toResponse(NotFoundException.require(roles.findByCode(code), "Crew role", code));
    }

    public CrewRoleResponse findById(Long id) {
        return mapper.toResponse(require(id));
    }

    @Transactional
    public CrewRoleResponse create(CrewRoleRequest request) {
        return mapper.toResponse(roles.save(mapper.toEntity(request)));
    }

    @Transactional
    public CrewRoleResponse update(Long id, CrewRoleRequest request) {
        CrewRole role = require(id);
        mapper.copy(request, role);
        return mapper.toResponse(roles.save(role));
    }

    @Transactional
    public void delete(Long id) {
        roles.delete(require(id));
    }

    private CrewRole require(Long id) {
        return NotFoundException.require(roles.findById(id), "Crew role", id);
    }
}
