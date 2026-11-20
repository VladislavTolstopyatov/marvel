-- ============================================================================
-- V12: фото для людей и персонажей, оставшихся без изображений
-- (после V8/V9/V10 и чистки дубликатов-заглушек). EN Wikipedia, external URL —
-- GET /api/media/{id}/content отдаёт 302, файлы качаются браузером из интернета.
-- Сгенерировано скриптом scripts/fill-missing-photos.mjs (данные Wikipedia).
-- ============================================================================

alter table media_objects alter column object_key type text;

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/5/54/Alan_Taylor_2013_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Angelina_Jolie-643531_%28cropped%29.jpg/960px-Angelina_Jolie-643531_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Ryan-fleck-anne-boden.jpg/330px-Ryan-fleck-anne-boden.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Awkwafina_by_Gage_Skidmore.jpg/960px-Awkwafina_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/Ben_Mendelsohn_by_Gage_Skidmore.jpg/960px-Ben_Mendelsohn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg/960px-Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/2/28/Craig_Armstrong_%28Composer%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/webp', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Chlo%C3%A9_Zhao_at_the_2026_Berlin_International_Film_Festival-68507.jpg/960px-Chlo%C3%A9_Zhao_at_the_2026_Berlin_International_Film_Festival-68507.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/32/David_Harbour_2025.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/Destin_Daniel_Cretton_by_Gage_Skidmore.jpg/960px-Destin_Daniel_Cretton_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e0/Ebon_Moss-Bachrach_at_the_2026_New_York_Film_Festival_%282%29_%28cropped%29.jpg/960px-Ebon_Moss-Bachrach_at_the_2026_New_York_Film_Festival_%282%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/Emily_VanCamp_at_Televerse_2026.jpg/960px-Emily_VanCamp_at_Televerse_2026.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Gemma_Chan_at_the_2026_Berlin_International_Film_Festival-69949_%28cropped%29.jpg/960px-Gemma_Chan_at_the_2026_Berlin_International_Film_Festival-69949_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/81/Harrison_Ford_-_Televerse_2025-03.jpg/960px-Harrison_Ford_-_Televerse_2025-03.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/Jacob_Batalon_%2828035642754%29_%28cropped%29.jpg/960px-Jacob_Batalon_%2828035642754%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/Jake_Gyllenhaal_2019_by_Glenn_Francis.jpg/960px-Jake_Gyllenhaal_2019_by_Glenn_Francis.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/a/a3/Jake_Schreier_Deauville_2012.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/John_Debney.JPG/960px-John_Debney.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/John_Murphy_by_Gage_Skidmore.jpg/960px-John_Murphy_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/3/32/Kit_harrington_by_sachyn_mital_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/2/2f/Lashana_Lynch_interview_2019.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/b/ba/Lorne_Balfe.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Marisa_Tomei_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg/960px-Marisa_Tomei_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/Sundance_Film_Festival_2024_-_DEVO_-_Mark_Mothersbaugh-104A2603.jpg/960px-Sundance_Film_Festival_2024_-_DEVO_-_Mark_Mothersbaugh-104A2603.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Matt_Shakman.png/960px-Matt_Shakman.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/png', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/Michael_Keaton-63916_%28cropped%29.jpg/960px-Michael_Keaton-63916_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Nia_DaCosta_on_the_Green_Carpet_at_the_2025_Zurich_Film_Festival_11.jpg/960px-Nia_DaCosta_on_the_Green_Carpet_at_the_2025_Zurich_Film_Festival_11.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/PaulBettany-byPhilipRomano.jpg/960px-PaulBettany-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/Richard_Madden_%2848462874707%29_%28cropped%29.jpg/960px-Richard_Madden_%2848462874707%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/0/03/Tell_Them_Willie_Boy_Is_Here_%E2%80%93_Robert_Redford_photo.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/1/16/Ryan-fleck-anne-boden.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/9/94/Sadie_Sink_%2843914734441%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/MKr383631_Salma_Hayek_%28Women_In_Motion%2C_Cannes_2025%29_crop.jpg/960px-MKr383631_Salma_Hayek_%28Women_In_Motion%2C_Cannes_2025%29_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Sam_Raimi_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg/960px-Sam_Raimi_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/43/Shawn_Levy_by_Gage_Skidmore_2.jpg/960px-Shawn_Levy_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Tilda_Swinton_at_Berlinale_2025-2.jpg/960px-Tilda_Swinton_at_Berlinale_2025-2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/40/Tony_Leung_as_the_President_of_the_International_Competition_Jury_at_Opening_Ceremony_of_the_Tokyo_International_Film_Festival_2024_%2854578353950%29.jpg/960px-Tony_Leung_as_the_President_of_the_International_Competition_Jury_at_Opening_Ceremony_of_the_Tokyo_International_Film_Festival_2024_%2854578353950%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/83/Vin_Diesel_by_Gage_Skidmore_2.jpg/960px-Vin_Diesel_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Wyatt_Russell_at_Comic_Con_Connections_26_19_%28cropped%29.jpg/960px-Wyatt_Russell_at_Comic_Con_Connections_26_19_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/f/f6/Scarlett_Johansson_as_Black_Widow.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/e/e4/Invisible_Woman.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/c/c7/Human_Torch_%28Johnny_Storm%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/en/9/95/Thing_%28Marvel_Comics%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/png', 0),
    ('external', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bf/Joseph_Quinn_by_Gage_Skidmore.jpg/960px-Joseph_Quinn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', 'image/jpeg', 0),
    ('external', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Guests_at_the_2026_Met_Gala_416_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', 'image/jpeg', 0)
on conflict (bucket, object_key) do nothing;

-- ---------- портреты людей ----------
insert into person_images (person_id, media_object_id, role, alt_text, sort_order, is_primary)
select p.id, mo.id, 'portrait', p.full_name, 1, true
from (values
    ('alan-taylor', 'https://upload.wikimedia.org/wikipedia/commons/5/54/Alan_Taylor_2013_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('angelina-jolie', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Angelina_Jolie-643531_%28cropped%29.jpg/960px-Angelina_Jolie-643531_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('anna-boden', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Ryan-fleck-anne-boden.jpg/330px-Ryan-fleck-anne-boden.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('awkwafina', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Awkwafina_by_Gage_Skidmore.jpg/960px-Awkwafina_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('ben-mendelsohn', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/Ben_Mendelsohn_by_Gage_Skidmore.jpg/960px-Ben_Mendelsohn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('bradley-cooper', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg/960px-Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('craig-armstrong', 'https://upload.wikimedia.org/wikipedia/en/2/28/Craig_Armstrong_%28Composer%29.webp?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('chloe-zhao', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Chlo%C3%A9_Zhao_at_the_2026_Berlin_International_Film_Festival-68507.jpg/960px-Chlo%C3%A9_Zhao_at_the_2026_Berlin_International_Film_Festival-68507.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('danny-ramirez', 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Guests_at_the_2026_Met_Gala_416_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('david-harbour', 'https://upload.wikimedia.org/wikipedia/commons/3/32/David_Harbour_2025.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('destin-daniel-cretton', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/Destin_Daniel_Cretton_by_Gage_Skidmore.jpg/960px-Destin_Daniel_Cretton_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('ebon-moss-bachrach', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e0/Ebon_Moss-Bachrach_at_the_2026_New_York_Film_Festival_%282%29_%28cropped%29.jpg/960px-Ebon_Moss-Bachrach_at_the_2026_New_York_Film_Festival_%282%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('emily-vancamp', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/Emily_VanCamp_at_Televerse_2026.jpg/960px-Emily_VanCamp_at_Televerse_2026.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('gemma-chan', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Gemma_Chan_at_the_2026_Berlin_International_Film_Festival-69949_%28cropped%29.jpg/960px-Gemma_Chan_at_the_2026_Berlin_International_Film_Festival-69949_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('harrison-ford', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/81/Harrison_Ford_-_Televerse_2025-03.jpg/960px-Harrison_Ford_-_Televerse_2025-03.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('jacob-batalon', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/Jacob_Batalon_%2828035642754%29_%28cropped%29.jpg/960px-Jacob_Batalon_%2828035642754%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('jake-gyllenhaal', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/Jake_Gyllenhaal_2019_by_Glenn_Francis.jpg/960px-Jake_Gyllenhaal_2019_by_Glenn_Francis.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('jake-schreier', 'https://upload.wikimedia.org/wikipedia/commons/a/a3/Jake_Schreier_Deauville_2012.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('john-debney', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/John_Debney.JPG/960px-John_Debney.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('john-murphy', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/John_Murphy_by_Gage_Skidmore.jpg/960px-John_Murphy_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('joseph-quinn', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bf/Joseph_Quinn_by_Gage_Skidmore.jpg/960px-Joseph_Quinn_by_Gage_Skidmore.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('kit-harington', 'https://upload.wikimedia.org/wikipedia/commons/3/32/Kit_harrington_by_sachyn_mital_%28cropped_2%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('lashana-lynch', 'https://upload.wikimedia.org/wikipedia/commons/2/2f/Lashana_Lynch_interview_2019.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('lorne-balfe', 'https://upload.wikimedia.org/wikipedia/commons/b/ba/Lorne_Balfe.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('marisa-tomei', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Marisa_Tomei_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg/960px-Marisa_Tomei_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('mark-mothersbaugh', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/Sundance_Film_Festival_2024_-_DEVO_-_Mark_Mothersbaugh-104A2603.jpg/960px-Sundance_Film_Festival_2024_-_DEVO_-_Mark_Mothersbaugh-104A2603.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('matt-shakman', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Matt_Shakman.png/960px-Matt_Shakman.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('michael-keaton', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/Michael_Keaton-63916_%28cropped%29.jpg/960px-Michael_Keaton-63916_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('nia-dacosta', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Nia_DaCosta_on_the_Green_Carpet_at_the_2025_Zurich_Film_Festival_11.jpg/960px-Nia_DaCosta_on_the_Green_Carpet_at_the_2025_Zurich_Film_Festival_11.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('paul-bettany', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/PaulBettany-byPhilipRomano.jpg/960px-PaulBettany-byPhilipRomano.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('richard-madden', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/Richard_Madden_%2848462874707%29_%28cropped%29.jpg/960px-Richard_Madden_%2848462874707%29_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('robert-redford', 'https://upload.wikimedia.org/wikipedia/commons/0/03/Tell_Them_Willie_Boy_Is_Here_%E2%80%93_Robert_Redford_photo.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('ryan-fleck', 'https://upload.wikimedia.org/wikipedia/commons/1/16/Ryan-fleck-anne-boden.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('sadie-sink', 'https://upload.wikimedia.org/wikipedia/commons/9/94/Sadie_Sink_%2843914734441%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('salma-hayek', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/MKr383631_Salma_Hayek_%28Women_In_Motion%2C_Cannes_2025%29_crop.jpg/960px-MKr383631_Salma_Hayek_%28Women_In_Motion%2C_Cannes_2025%29_crop.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('sam-raimi', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Sam_Raimi_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg/960px-Sam_Raimi_Photo_Op_GalaxyCon_Raleigh_2024_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('shawn-levy', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/43/Shawn_Levy_by_Gage_Skidmore_2.jpg/960px-Shawn_Levy_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('tilda-swinton', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Tilda_Swinton_at_Berlinale_2025-2.jpg/960px-Tilda_Swinton_at_Berlinale_2025-2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('tony-leung', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/40/Tony_Leung_as_the_President_of_the_International_Competition_Jury_at_Opening_Ceremony_of_the_Tokyo_International_Film_Festival_2024_%2854578353950%29.jpg/960px-Tony_Leung_as_the_President_of_the_International_Competition_Jury_at_Opening_Ceremony_of_the_Tokyo_International_Film_Festival_2024_%2854578353950%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('vin-diesel', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/83/Vin_Diesel_by_Gage_Skidmore_2.jpg/960px-Vin_Diesel_by_Gage_Skidmore_2.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'),
    ('wyatt-russell', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Wyatt_Russell_at_Comic_Con_Connections_26_19_%28cropped%29.jpg/960px-Wyatt_Russell_at_Comic_Con_Connections_26_19_%28cropped%29.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail')
) as v(person_slug, url)
join people p on p.slug = v.person_slug
join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'
where not exists (select 1 from person_images pi where pi.person_id = p.id);

-- ---------- портреты персонажей ----------
insert into character_images (character_id, media_object_id, role, alt_text, sort_order, is_primary)
select c.id, mo.id, 'portrait', c.name, 1, true
from (values
    ('natasha-romanoff', 'https://upload.wikimedia.org/wikipedia/en/f/f6/Scarlett_Johansson_as_Black_Widow.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('sue-storm', 'https://upload.wikimedia.org/wikipedia/en/e/e4/Invisible_Woman.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('johnny-storm', 'https://upload.wikimedia.org/wikipedia/en/c/c7/Human_Torch_%28Johnny_Storm%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'),
    ('ben-grimm', 'https://upload.wikimedia.org/wikipedia/en/9/95/Thing_%28Marvel_Comics%29.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled')
) as v(char_slug, url)
join characters c on c.slug = v.char_slug
join media_objects mo on mo.object_key = v.url and mo.bucket = 'external'
where not exists (select 1 from character_images ci where ci.character_id = c.id);
