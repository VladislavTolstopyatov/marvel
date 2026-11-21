-- ============================================================================
-- V20: Джин Грей — персонаж Сэйди Синк в «Человеке-пауке: Новый день»
-- (роль раскрыта пользователем). Фото — сет-стилл из seed-photos/characters/
-- jean-grey.png; файл заливается в MinIO контейнером minio-init
-- (mc cp --recursive /seed/), поэтому переживает пересоздание volumes.
-- ============================================================================

insert into characters (slug, name, real_name, biography, species, first_appearance)
values
    ('jean-grey', 'Джин Грей', 'Джин Элейн Грей',
     'Мутантка-телепат с мощнейшим телекинезом, одна из ключевых «Людей Икс». Её вторая сущность — Феникс, разрушительная сила звёздного огня.',
     'Мутант', 'Человек-паук: Новый день')
on conflict (slug) do nothing;

update movie_cast mc
set character_id = (select id from characters where slug = 'jean-grey')
where mc.person_id = (select id from people where slug = 'sadie-sink')
  and mc.movie_id = (select id from movies where slug = 'spider-man-brand-new-day')
  and mc.character_id is null;

insert into media_objects (bucket, object_key, mime_type, size_bytes)
values ('marvel-photos', 'characters/jean-grey.png', 'image/png', 571759)
on conflict (bucket, object_key) do nothing;

insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)
select c.id, mo.id, 'portrait', c.name, 1, true
from characters c, media_objects mo
where c.slug = 'jean-grey'
  and mo.bucket = 'marvel-photos'
  and mo.object_key = 'characters/jean-grey.png'
  and not exists (select 1 from character_images ci where ci.character_id = c.id);

insert into character_relations (character_id, related_character_id, relation)
select ca.id, cb.id, v.relation
from (values
    ('jean-grey', 'wolverine', 'ally'),
    ('jean-grey', 'cassandra-nova', 'enemy')
) as v(a, b, relation)
join characters ca on ca.slug = v.a
join characters cb on cb.slug = v.b
where not exists (
    select 1 from character_relations r
    where r.relation = v.relation
      and ((r.character_id = ca.id and r.related_character_id = cb.id)
        or (r.character_id = cb.id and r.related_character_id = ca.id))
);
