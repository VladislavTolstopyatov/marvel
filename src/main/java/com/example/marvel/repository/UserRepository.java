package com.example.marvel.repository;

import com.example.marvel.entity.User;
import com.example.marvel.entity.UserRole;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByLogin(String login);

    boolean existsByLogin(String login);

    boolean existsByRole(UserRole role);
}
