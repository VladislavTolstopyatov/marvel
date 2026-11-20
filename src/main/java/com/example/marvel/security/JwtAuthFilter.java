package com.example.marvel.security;

import com.example.marvel.entity.User;
import com.example.marvel.repository.UserRepository;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

/**
 * Не помечен @Component: бин создаётся в SecurityConfig, чтобы web-срезы тестов
 * (@WebMvcTest) не подтягивали фильтр вместе с его зависимостями.
 *
 * Токен считается валидным, только если пользователь с таким логином ещё есть
 * в базе — иначе удалённые/пересозданные пользователи с «призрачными» токенами
 * получали бы доступ по старой подписи. Роль берётся из базы, а не из клейма.
 */
@RequiredArgsConstructor
public class JwtAuthFilter extends OncePerRequestFilter {

    private final JwtService jwt;
    private final UserRepository users;

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ") && SecurityContextHolder.getContext().getAuthentication() == null) {
            jwt.parse(header.substring(7)).ifPresent(claims -> {
                String login = claims.getSubject();
                if (login != null) {
                    users.findByLogin(login).ifPresent(user -> {
                        var authentication = new UsernamePasswordAuthenticationToken(
                                login, null, List.of(new SimpleGrantedAuthority("ROLE_" + user.getRole().name())));
                        SecurityContextHolder.getContext().setAuthentication(authentication);
                    });
                }
            });
        }
        chain.doFilter(request, response);
    }
}
