-- ============================================================================
-- V25: фото Дэвида Кейна (голос Арисхема, V22) — предоставлено пользователем.
-- Файл seed-photos/people/david-kaye.png заливается в MinIO контейнером
-- minio-init (mc cp --recursive /seed/), поэтому переживает пересоздание.
-- ============================================================================

insert into media_objects (bucket, object_key, mime_type, size_bytes)
values ('marvel-photos', 'people/david-kaye.png', 'image/png', 882901)
on conflict (bucket, object_key) do nothing;

insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)
select p.id, mo.id, 'portrait', p.full_name, 1, true
from people p, media_objects mo
where p.slug = 'david-kaye'
  and mo.bucket = 'marvel-photos'
  and mo.object_key = 'people/david-kaye.png'
  and not exists (select 1 from person_images pi where pi.person_id = p.id);
