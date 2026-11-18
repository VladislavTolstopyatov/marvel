package com.example.marvel.mapper;

import com.example.marvel.dto.CrewRoleRequest;
import com.example.marvel.dto.CrewRoleResponse;
import com.example.marvel.entity.CrewRole;
import org.springframework.stereotype.Component;

@Component
public class CrewRoleMapper {

    public CrewRoleResponse toResponse(CrewRole role) {
        return new CrewRoleResponse(role.getId(), role.getCode(), role.getTitle());
    }

    public CrewRole toEntity(CrewRoleRequest request) {
        CrewRole role = new CrewRole();
        copy(request, role);
        return role;
    }

    public void copy(CrewRoleRequest request, CrewRole role) {
        role.setCode(request.code());
        role.setTitle(request.title());
    }
}
