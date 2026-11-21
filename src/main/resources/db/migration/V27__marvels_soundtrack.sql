-- ============================================================================
-- V27__marvels_soundtrack.sql: саундтреки из ost-inbox (файлы предоставлены пользователем).
-- Аудио лежит в MinIO: marvel-photos/audio/<фильм>/<файл>.mp3;
-- файлы заливаются контейнером minio-init (./ost-inbox:/seed-audio).
-- Заменяют прежние треки перечисленных фильмов; the-marvels и прочие
-- без папок не тронуты. Сгенерировано scripts/process-ost-inbox.mjs.
-- ============================================================================

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('marvel-photos', 'audio/the-marvels/11. Evacuation.mp3', 'audio/mpeg', 20249911),
    ('marvel-photos', 'audio/the-marvels/12. Connected.mp3', 'audio/mpeg', 7399754),
    ('marvel-photos', 'audio/the-marvels/13. Hala.mp3', 'audio/mpeg', 7284805),
    ('marvel-photos', 'audio/the-marvels/14. Arrival on Aladna.mp3', 'audio/mpeg', 5817794),
    ('marvel-photos', 'audio/the-marvels/15. Voices of Aladna.mp3', 'audio/mpeg', 18091164),
    ('marvel-photos', 'audio/the-marvels/16. War Preparations.mp3', 'audio/mpeg', 5140698)
on conflict (bucket, object_key) do nothing;

-- the-marvels
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'the-marvels');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Evacuation', 1, 451, 'null', 'audio/the-marvels/11. Evacuation.mp3'),
    ('Connected', 2, 129, 'null', 'audio/the-marvels/12. Connected.mp3'),
    ('Hala', 3, 126, 'null', 'audio/the-marvels/13. Hala.mp3'),
    ('Arrival on Aladna', 4, 90, 'null', 'audio/the-marvels/14. Arrival on Aladna.mp3'),
    ('Voices of Aladna', 5, 397, 'null', 'audio/the-marvels/15. Voices of Aladna.mp3'),
    ('War Preparations', 6, 73, 'null', 'audio/the-marvels/16. War Preparations.mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'the-marvels'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

delete from media_objects mo
where not exists (select 1 from movie_images x where x.media_object_id = mo.id)
  and not exists (select 1 from character_images x where x.media_object_id = mo.id)
  and not exists (select 1 from person_images x where x.media_object_id = mo.id)
  and not exists (select 1 from soundtracks x where x.cover_media_id = mo.id)
  and not exists (select 1 from tracks x where x.audio_media_id = mo.id);
