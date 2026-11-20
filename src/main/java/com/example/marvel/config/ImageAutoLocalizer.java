package com.example.marvel.config;

import com.example.marvel.repository.MediaObjectRepository;
import com.example.marvel.service.MediaObjectService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * При первом запуске бекенда скачивает все внешние изображения (bucket = 'external')
 * с Wikipedia и сохраняет их в MinIO. После этого сайт полностью автономен.
 * При последующих запусках пропускается (нет external записей).
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class ImageAutoLocalizer implements ApplicationRunner {

    private final MediaObjectRepository mediaObjects;
    private final MediaObjectService mediaService;

    @Override
    public void run(ApplicationArguments args) {
        List<Long> externalIds = mediaObjects.findAll().stream()
                .filter(m -> "external".equals(m.getBucket()))
                .map(m -> m.getId())
                .toList();
        if (externalIds.isEmpty()) {
            log.info("ImageAutoLocalizer: все изображения уже локализованы в MinIO");
            return;
        }
        log.info("ImageAutoLocalizer: локализую {} изображений из Wikipedia в MinIO…", externalIds.size());
        int ok = 0, fail = 0;
        for (Long id : externalIds) {
            try {
                mediaService.localize(id);
                ok++;
            } catch (Exception e) {
                fail++;
                log.warn("ImageAutoLocalizer: media {} — {}", id, e.getMessage());
            }
        }
        log.info("ImageAutoLocalizer: завершено — {} локализовано, {} ошибок", ok, fail);
    }
}
