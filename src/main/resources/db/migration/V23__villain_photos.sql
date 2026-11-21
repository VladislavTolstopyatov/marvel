-- ============================================================================
-- V23: фото злодеев V22 (13 персонажей) и их актёров (12 человек).
-- Источники: EN-статьи Wikipedia; для злодеев без собственной статьи —
-- портрет актёра. Сгенерировано scripts/fill-villain-photos.mjs.
-- ============================================================================

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/Olga-Kurylenko.jpg/960px-Olga-Kurylenko.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/4/47/Ray_Winstone_2014.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Tim_Blake_Nelson_at_the_2026_Tribeca_Festival_-056.jpg/960px-Tim_Blake_Nelson_at_the_2026_Tribeca_Festival_-056.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/MJK_68238_Daniel_Br%C3%BChl_%28Berlinale_2020%29.jpg/960px-MJK_68238_Daniel_Br%C3%BChl_%28Berlinale_2020%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/48/Jude_Law-7806_%28cropped%29.jpg/960px-Jude_Law-7806_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/a/ab/Benedict_Cumberbatch-67555.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Bill_Skarsg%C3%A5rd_%2843573067882%29_%28cropped%29.jpg/960px-Bill_Skarsg%C3%A5rd_%2843573067882%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Kurt_Russell_by_Gage_Skidmore_2.jpg/960px-Kurt_Russell_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Chukwudi_Iwuji_2022.jpg/960px-Chukwudi_Iwuji_2022.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Willem_Dafoe_at_78th_Locarno_Film_Festival_%28cropped%29.jpg/960px-Willem_Dafoe_at_78th_Locarno_Film_Festival_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Alfred_Molina_2021.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/Christian_Bale-7837.jpg/960px-Christian_Bale-7837.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/b/b0/Celestials.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0)
on conflict (bucket, object_key) do nothing;

insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)
select c.id, mo.id, 'portrait', c.name, 1, true
from (values
    ('taskmaster', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/Olga-Kurylenko.jpg/960px-Olga-Kurylenko.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('dreykov', 'https://upload.wikimedia.org/wikipedia/commons/4/47/Ray_Winstone_2014.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('leader', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Tim_Blake_Nelson_at_the_2026_Tribeca_Festival_-056.jpg/960px-Tim_Blake_Nelson_at_the_2026_Tribeca_Festival_-056.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('zemo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/MJK_68238_Daniel_Br%C3%BChl_%28Berlinale_2020%29.jpg/960px-MJK_68238_Daniel_Br%C3%BChl_%28Berlinale_2020%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('yon-rogg', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/48/Jude_Law-7806_%28cropped%29.jpg/960px-Jude_Law-7806_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('dormammu', 'https://upload.wikimedia.org/wikipedia/commons/a/ab/Benedict_Cumberbatch-67555.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('kro', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Bill_Skarsg%C3%A5rd_%2843573067882%29_%28cropped%29.jpg/960px-Bill_Skarsg%C3%A5rd_%2843573067882%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('ego', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Kurt_Russell_by_Gage_Skidmore_2.jpg/960px-Kurt_Russell_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('high-evolutionary', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Chukwudi_Iwuji_2022.jpg/960px-Chukwudi_Iwuji_2022.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('green-goblin', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Willem_Dafoe_at_78th_Locarno_Film_Festival_%28cropped%29.jpg/960px-Willem_Dafoe_at_78th_Locarno_Film_Festival_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('doc-ock', 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Alfred_Molina_2021.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('gorr', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/Christian_Bale-7837.jpg/960px-Christian_Bale-7837.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('arishem', 'https://upload.wikimedia.org/wikipedia/en/b/b0/Celestials.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled')
) as v(char_slug, url)
join characters c on c.slug = v.char_slug
join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'
where not exists (select 1 from character_images ci where ci.character_id = c.id);

insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)
select p.id, mo.id, 'portrait', p.full_name, 1, true
from (values
    ('ray-winstone', 'https://upload.wikimedia.org/wikipedia/commons/4/47/Ray_Winstone_2014.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('olga-kurylenko', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/Olga-Kurylenko.jpg/960px-Olga-Kurylenko.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('tim-blake-nelson', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Tim_Blake_Nelson_at_the_2026_Tribeca_Festival_-056.jpg/960px-Tim_Blake_Nelson_at_the_2026_Tribeca_Festival_-056.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('daniel-bruhl', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/MJK_68238_Daniel_Br%C3%BChl_%28Berlinale_2020%29.jpg/960px-MJK_68238_Daniel_Br%C3%BChl_%28Berlinale_2020%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('jude-law', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/48/Jude_Law-7806_%28cropped%29.jpg/960px-Jude_Law-7806_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('kurt-russell', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/db/Kurt_Russell_by_Gage_Skidmore_2.jpg/960px-Kurt_Russell_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('chukwudi-iwuji', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Chukwudi_Iwuji_2022.jpg/960px-Chukwudi_Iwuji_2022.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('willem-dafoe', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Willem_Dafoe_at_78th_Locarno_Film_Festival_%28cropped%29.jpg/960px-Willem_Dafoe_at_78th_Locarno_Film_Festival_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('alfred-molina', 'https://upload.wikimedia.org/wikipedia/commons/1/1d/Alfred_Molina_2021.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('christian-bale', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/Christian_Bale-7837.jpg/960px-Christian_Bale-7837.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('bill-skarsgard', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Bill_Skarsg%C3%A5rd_%2843573067882%29_%28cropped%29.jpg/960px-Bill_Skarsg%C3%A5rd_%2843573067882%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail')
) as v(person_slug, url)
join people p on p.slug = v.person_slug
join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'
where not exists (select 1 from person_images pi where pi.person_id = p.id);
