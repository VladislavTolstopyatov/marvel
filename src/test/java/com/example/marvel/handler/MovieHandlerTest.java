package com.example.marvel.handler;

import com.example.marvel.exception.ApiExceptionHandler;
import com.example.marvel.exception.ConflictException;
import com.example.marvel.exception.NotFoundException;
import com.example.marvel.service.MovieService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.springframework.mock.web.MockMultipartFile;

@WebMvcTest(MovieHandler.class)
@AutoConfigureMockMvc(addFilters = false)
@Import(ApiExceptionHandler.class)
class MovieHandlerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private MovieService movies;

    @Test
    void listsMoviesByReleaseDate() throws Exception {
        when(movies.findByReleaseDate()).thenReturn(List.of());

        mockMvc.perform(get("/api/movies"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").isArray());
    }

    @Test
    void returnsNotFoundBody() throws Exception {
        when(movies.findById(9L)).thenThrow(new NotFoundException("Movie not found: 9"));

        mockMvc.perform(get("/api/movies/9"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.status").value(404))
                .andExpect(jsonPath("$.message").value("Movie not found: 9"));
    }

    @Test
    void returnsConflictBody() throws Exception {
        when(movies.create(any(), any())).thenThrow(new ConflictException("Movie slug already exists: iron-man"));

        mockMvc.perform(multipart("/api/movies")
                        .file(new MockMultipartFile(
                                "request", "", MediaType.APPLICATION_JSON_VALUE, "{}".getBytes())))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.status").value(409))
                .andExpect(jsonPath("$.message").value("Movie slug already exists: iron-man"));
    }
}
