package com.example.marvel.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.media.Content;
import io.swagger.v3.oas.models.media.IntegerSchema;
import io.swagger.v3.oas.models.media.MediaType;
import io.swagger.v3.oas.models.media.ObjectSchema;
import io.swagger.v3.oas.models.media.StringSchema;
import io.swagger.v3.oas.models.responses.ApiResponse;
import org.springdoc.core.customizers.OperationCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI marvelOpenApi() {
        return new OpenAPI().info(new Info()
                .title("Marvel catalog API")
                .version("v1")
                .description("Каталог фильмов, персонажей, саундтреков и фактов съёмок."));
    }

    @Bean
    public OperationCustomizer catalogErrors() {
        return (operation, handlerMethod) -> {
            if (!handlerMethod.getBeanType().getPackageName().equals("com.example.marvel.handler")) {
                return operation;
            }
            operation.getResponses().addApiResponse("400", error("Некорректный запрос"));
            operation.getResponses().addApiResponse("404", error("Сущность не найдена"));
            operation.getResponses().addApiResponse("409", error("Конфликт с существующими данными"));
            return operation;
        };
    }

    private ApiResponse error(String description) {
        ObjectSchema schema = new ObjectSchema();
        schema.addProperty("status", new IntegerSchema().example(400));
        schema.addProperty("error", new StringSchema().example("Bad Request"));
        schema.addProperty("message", new StringSchema().example(description));
        return new ApiResponse()
                .description(description)
                .content(new Content().addMediaType("application/json", new MediaType().schema(schema)));
    }
}
