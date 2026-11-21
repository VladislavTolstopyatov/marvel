-- ============================================================================
-- V15: заменяет фото персонажей с мёртвых Fandom-CDN ссылок (static.wikia.
-- nocookie.net недоступен из этой сети — карточки чёрные) на портреты из
-- EN-статей Wikipedia. Сгенерировано scripts/refresh-character-photos.mjs.
-- ============================================================================

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('external', 'https://thumb.wikimedia.org/wikipedia/en/thumb/4/4f/Alexander_Pierce.jpg/330px-Alexander_Pierce.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/4/46/America_Chavez_%28Design_from_2024%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/webp', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/5/56/The_Ancient_One_by_artist_Carl_Potts.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/a/a5/Betty_Ross_%28Red_She-Hulk%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/3/35/Youngavengerspresents5.PNG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/f/fb/Ryan_Reynolds_as_Deadpool_2016.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/8/83/Abomination_%28Emil_Blonsky%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/e/e6/Black_Panther_Vol4_37.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/a/a7/Galactus_%282018%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/e/ef/Hank_pym_1.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/e/ed/Jane_Foster_as_Mighty_Thor.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/c/c0/AVEN071.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/8/8f/Iman_Vellani_as_Kamala_Khan.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/7/7b/Mariahill.PNG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/6/6e/Monica_Rambeau_as_Photon_%282022%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/webp', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Nakia.jpg/330px-Nakia.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/0/0c/Karen_Gillan_as_Nebula.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/93/Okoye_2026.jpg/330px-Okoye_2026.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/1/15/Hayley_Atwell_as_Peggy_Carter.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/6/69/Avengers-43.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/4/4b/Red_Skull_%28Johann_Shmidt%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/f/f2/Ronan_the_Accuser_design.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/e/ef/Shalla-Bal.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/7/74/Ultron_%28Marvel_Comics_character%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/Hugh_Jackman_as_Wolverine.png/330px-Hugh_Jackman_as_Wolverine.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/c/c3/Yondu2cover.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0)
on conflict (bucket, object_key) do nothing;

update character_images ci
set media_object_id = mo.id
from (values
    ('alexander-pierce', 'https://thumb.wikimedia.org/wikipedia/en/thumb/4/4f/Alexander_Pierce.jpg/330px-Alexander_Pierce.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('america-chavez', 'https://upload.wikimedia.org/wikipedia/en/4/46/America_Chavez_%28Design_from_2024%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('ancient-one', 'https://upload.wikimedia.org/wikipedia/en/5/56/The_Ancient_One_by_artist_Carl_Potts.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('betty-ross', 'https://upload.wikimedia.org/wikipedia/en/a/a5/Betty_Ross_%28Red_She-Hulk%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('cassie-lang', 'https://upload.wikimedia.org/wikipedia/en/3/35/Youngavengerspresents5.PNG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('deadpool', 'https://upload.wikimedia.org/wikipedia/en/f/fb/Ryan_Reynolds_as_Deadpool_2016.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('emil-blonsky', 'https://upload.wikimedia.org/wikipedia/en/8/83/Abomination_%28Emil_Blonsky%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('erik-killmonger', 'https://upload.wikimedia.org/wikipedia/en/e/e6/Black_Panther_Vol4_37.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('galactus', 'https://upload.wikimedia.org/wikipedia/en/a/a7/Galactus_%282018%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('hank-pym', 'https://upload.wikimedia.org/wikipedia/en/e/ef/Hank_pym_1.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('jane-foster', 'https://upload.wikimedia.org/wikipedia/en/e/ed/Jane_Foster_as_Mighty_Thor.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('janet-van-dyne', 'https://upload.wikimedia.org/wikipedia/en/c/c0/AVEN071.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('kamala-khan', 'https://upload.wikimedia.org/wikipedia/en/8/8f/Iman_Vellani_as_Kamala_Khan.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('maria-hill', 'https://upload.wikimedia.org/wikipedia/en/7/7b/Mariahill.PNG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('monica-rambo', 'https://upload.wikimedia.org/wikipedia/en/6/6e/Monica_Rambeau_as_Photon_%282022%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('nakia', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Nakia.jpg/330px-Nakia.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('nebula', 'https://upload.wikimedia.org/wikipedia/en/0/0c/Karen_Gillan_as_Nebula.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('okoye', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/93/Okoye_2026.jpg/330px-Okoye_2026.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('peggy-carter', 'https://upload.wikimedia.org/wikipedia/en/1/15/Hayley_Atwell_as_Peggy_Carter.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('red-guardian', 'https://upload.wikimedia.org/wikipedia/en/6/69/Avengers-43.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('red-skull', 'https://upload.wikimedia.org/wikipedia/en/4/4b/Red_Skull_%28Johann_Shmidt%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('ronan', 'https://upload.wikimedia.org/wikipedia/en/f/f2/Ronan_the_Accuser_design.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('shalla-bal', 'https://upload.wikimedia.org/wikipedia/en/e/ef/Shalla-Bal.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('ultron', 'https://upload.wikimedia.org/wikipedia/en/7/74/Ultron_%28Marvel_Comics_character%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('wolverine', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/Hugh_Jackman_as_Wolverine.png/330px-Hugh_Jackman_as_Wolverine.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('yondu', 'https://upload.wikimedia.org/wikipedia/en/c/c3/Yondu2cover.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled')
) as v(char_slug, url), characters c, media_objects mo
where ci.character_id = c.id
  and c.slug = v.char_slug
  and mo.object_key = v.url
  and mo.bucket = 'external';

update character_images ci
set media_object_id = pi.media_object_id
from (values
    ('cassandra-nova', 'emma-corrin'),
    ('dar-benn', 'zawe-ashton'),
    ('ivan-vanko', 'mickey-rourke'),
    ('justin-hammer', 'sam-rockwell'),
    ('namor', 'tenoch-huerta'),
    ('korg', 'taika-waititi'),
    ('darren-cross', 'corey-stoll'),
    ('valkyrie', 'tessa-thompson'),
    ('heimdall', 'idris-elba'),
    ('odin', 'anthony-hopkins'),
    ('ramonda', 'angela-bassett')
) as v(char_slug, person_slug), characters c, people p, person_images pi
where ci.character_id = c.id
  and c.slug = v.char_slug
  and p.slug = v.person_slug
  and pi.person_id = p.id;

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Michael_Pe%C3%B1a-4389.jpg/960px-Michael_Pe%C3%B1a-4389.jpg', 'image/jpeg', 0)
on conflict (bucket, object_key) do nothing;

update character_images ci
set media_object_id = mo.id
from (values
    ('luis', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Michael_Pe%C3%B1a-4389.jpg/960px-Michael_Pe%C3%B1a-4389.jpg')
) as v(char_slug, url), characters c, media_objects mo
where ci.character_id = c.id
  and c.slug = v.char_slug
  and mo.object_key = v.url
  and mo.bucket = 'external';

delete from media_objects mo
where not exists (select 1 from movie_images x where x.media_object_id = mo.id)
  and not exists (select 1 from character_images x where x.media_object_id = mo.id)
  and not exists (select 1 from person_images x where x.media_object_id = mo.id)
  and not exists (select 1 from soundtracks x where x.cover_media_id = mo.id)
  and not exists (select 1 from tracks x where x.audio_media_id = mo.id);
