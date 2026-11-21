-- ============================================================================
-- V24: чинит два мусорных фото персонажей (поиск ru.wikipedia попадал в чужие
-- статьи): Джон Уокер получил фото церемонии награждения ВВС, Сентри —
-- фотографию самолёта ДРЛО E-3 Sentry. Заменяем на портреты актёров
-- (Уайатт Расселл и Льюис Пулман из person_images), мусорные media удаляем.
-- ============================================================================

update character_images ci
set media_object_id = pi.media_object_id
from (values
    ('john-walker', 'wyatt-russell'),
    ('sentry', 'lewis-pullman')
) as v(char_slug, person_slug), characters c, people p, person_images pi
where ci.character_id = c.id
  and c.slug = v.char_slug
  and p.slug = v.person_slug
  and pi.person_id = p.id;

delete from media_objects mo
where not exists (select 1 from movie_images x where x.media_object_id = mo.id)
  and not exists (select 1 from character_images x where x.media_object_id = mo.id)
  and not exists (select 1 from person_images x where x.media_object_id = mo.id)
  and not exists (select 1 from soundtracks x where x.cover_media_id = mo.id)
  and not exists (select 1 from tracks x where x.audio_media_id = mo.id);
