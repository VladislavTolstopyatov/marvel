-- ============================================================================
-- V26: саундтреки из ost-inbox (файлы предоставлены пользователем).
-- Аудио лежит в MinIO: marvel-photos/audio/<фильм>/<файл>.mp3;
-- файлы заливаются контейнером minio-init (./ost-inbox:/seed-audio).
-- Заменяют прежние треки перечисленных фильмов; the-marvels и прочие
-- без папок не тронуты. Сгенерировано scripts/process-ost-inbox.mjs.
-- ============================================================================

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('marvel-photos', 'audio/ant-man/Christophe Beck - Ava''s Story (musify.club).mp3', 'audio/mpeg', 11038794),
    ('marvel-photos', 'audio/ant-man/Christophe Beck - Ghost In The Machine (musify.club).mp3', 'audio/mpeg', 2992009),
    ('marvel-photos', 'audio/ant-man/Christophe Beck - It Ain''t Over Till The Wasp Lady Stings (musify.club).mp3', 'audio/mpeg', 6167492),
    ('marvel-photos', 'audio/ant-man/Christophe Beck - Prologue (musify.club).mp3', 'audio/mpeg', 8873789),
    ('marvel-photos', 'audio/ant-man/Christophe Beck - World''s Greatest Grandma (musify.club).mp3', 'audio/mpeg', 3753747),
    ('marvel-photos', 'audio/avengers-age-of-ultron/Brian Tyler - Avengers Age Of Ultron Title (musify.club).mp3', 'audio/mpeg', 1778548),
    ('marvel-photos', 'audio/avengers-age-of-ultron/Brian Tyler - Birth Of Ultron (musify.club).mp3', 'audio/mpeg', 7447105),
    ('marvel-photos', 'audio/avengers-age-of-ultron/Brian Tyler - Breaking And Entering (musify.club).mp3', 'audio/mpeg', 7393821),
    ('marvel-photos', 'audio/avengers-age-of-ultron/Brian Tyler - Rise Together (musify.club).mp3', 'audio/mpeg', 5770042),
    ('marvel-photos', 'audio/avengers-age-of-ultron/Danny Elfman - Heroes (musify.club).mp3', 'audio/mpeg', 5118020),
    ('marvel-photos', 'audio/avengers-age-of-ultron/Danny Elfman - It Begins (musify.club).mp3', 'audio/mpeg', 6535949),
    ('marvel-photos', 'audio/captain-america-civil-war/Henry Jackman - A New Recruit.mp3', 'audio/mpeg', 1737303),
    ('marvel-photos', 'audio/captain-america-civil-war/Henry Jackman - Ancestral Call.mp3', 'audio/mpeg', 2528920),
    ('marvel-photos', 'audio/captain-america-civil-war/Henry Jackman - Civil War.mp3', 'audio/mpeg', 4277651),
    ('marvel-photos', 'audio/captain-america-civil-war/Henry Jackman - Larger Than Life.mp3', 'audio/mpeg', 3552506),
    ('marvel-photos', 'audio/captain-america-civil-war/Henry Jackman - Standoff.mp3', 'audio/mpeg', 3876408),
    ('marvel-photos', 'audio/captain-america-civil-war/Hi-Finesse - Event Horizon.mp3', 'audio/mpeg', 6642526),
    ('marvel-photos', 'audio/captain-america-first-avenger/Alan Silvestri - Captain America Main Titles (musify.club).mp3', 'audio/mpeg', 2431196),
    ('marvel-photos', 'audio/captain-america-first-avenger/Alan Silvestri - Farewell To Bucky (musify.club).mp3', 'audio/mpeg', 7019343),
    ('marvel-photos', 'audio/captain-america-first-avenger/Alan Silvestri - Frozen Wasteland (musify.club).mp3', 'audio/mpeg', 4736241),
    ('marvel-photos', 'audio/captain-america-first-avenger/Alan Silvestri - Hydra Lab (musify.club).mp3', 'audio/mpeg', 4745645),
    ('marvel-photos', 'audio/captain-america-first-avenger/Alan Silvestri - Schmidt''s Treasure (musify.club).mp3', 'audio/mpeg', 7452975),
    ('marvel-photos', 'audio/captain-america-first-avenger/Alan Silvestri - Training The Supersoldier (musify.club).mp3', 'audio/mpeg', 2940061),
    ('marvel-photos', 'audio/captain-america-the-winter-soldier/Henry Jackman - An Old Friend (musify.club).mp3', 'audio/mpeg', 7501082),
    ('marvel-photos', 'audio/captain-america-the-winter-soldier/Henry Jackman - Fury (musify.club).mp3', 'audio/mpeg', 9954484),
    ('marvel-photos', 'audio/captain-america-the-winter-soldier/Henry Jackman - Lemurian Star (musify.club).mp3', 'audio/mpeg', 7513621),
    ('marvel-photos', 'audio/captain-america-the-winter-soldier/Henry Jackman - Project Insight (musify.club).mp3', 'audio/mpeg', 3632874),
    ('marvel-photos', 'audio/captain-america-the-winter-soldier/Henry Jackman - The Smithsonian (musify.club).mp3', 'audio/mpeg', 3914996),
    ('marvel-photos', 'audio/doctor-strange/Michael Giacchino - A Long Strange Trip (musify.club).mp3', 'audio/mpeg', 6014946),
    ('marvel-photos', 'audio/doctor-strange/Michael Giacchino - Ancient Sorcerer''s Secret (musify.club).mp3', 'audio/mpeg', 6338876),
    ('marvel-photos', 'audio/doctor-strange/Michael Giacchino - Mystery Training (musify.club).mp3', 'audio/mpeg', 4613731),
    ('marvel-photos', 'audio/doctor-strange/Michael Giacchino - Reading Is Fundamental (musify.club).mp3', 'audio/mpeg', 4036960),
    ('marvel-photos', 'audio/doctor-strange/Michael Giacchino - The Eyes Have It (musify.club).mp3', 'audio/mpeg', 3405829),
    ('marvel-photos', 'audio/doctor-strange/Michael Giacchino - The Hands Dealt (musify.club).mp3', 'audio/mpeg', 7101632),
    ('marvel-photos', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Family History (musify.club).mp3', 'audio/mpeg', 9236122),
    ('marvel-photos', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Groot Expectations (musify.club).mp3', 'audio/mpeg', 4781730),
    ('marvel-photos', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Showtime A-Holes (musify.club).mp3', 'audio/mpeg', 3592632),
    ('marvel-photos', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Space Chase (musify.club).mp3', 'audio/mpeg', 8119120),
    ('marvel-photos', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - The Mantis Touch (musify.club).mp3', 'audio/mpeg', 4633350),
    ('marvel-photos', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Vs The Abilisk (musify.club).mp3', 'audio/mpeg', 6282195),
    ('marvel-photos', 'audio/iron-man/Ramin Djawadi - Driving With The Top Down (OST Iron man Железный человек 2008).mp3', 'audio/mpeg', 4607418),
    ('marvel-photos', 'audio/iron-man/Ramin Djawadi - Fireman (OST _Ironman_ (2008)).mp3', 'audio/mpeg', 3156681),
    ('marvel-photos', 'audio/iron-man/Ramin Djawadi - Iron Man.mp3', 'audio/mpeg', 5098938),
    ('marvel-photos', 'audio/iron-man/Ramin Djawadi - Mark I (OST Iron Man 1).mp3', 'audio/mpeg', 5655659),
    ('marvel-photos', 'audio/iron-man/Ramin Djawadi - Mark II - Iron Man OST.mp3', 'audio/mpeg', 4063235),
    ('marvel-photos', 'audio/spider-man-homecoming/Canned Heat - Going Up The Country (musify.club).mp3', 'audio/mpeg', 6917053),
    ('marvel-photos', 'audio/spider-man-homecoming/Galactic, Troy Trombone Shorty Andrews, Corey Henry - Cineramascope (musify.club).mp3', 'audio/mpeg', 7819890),
    ('marvel-photos', 'audio/spider-man-homecoming/Ramones - Blitzkrieg Bop (musify.club).mp3', 'audio/mpeg', 5339161),
    ('marvel-photos', 'audio/spider-man-homecoming/Scip The Great - Do It Betta (musify.club).mp3', 'audio/mpeg', 1535736),
    ('marvel-photos', 'audio/spider-man-homecoming/Soneros De Verdad - A Buena Vista (musify.club).mp3', 'audio/mpeg', 7776407),
    ('marvel-photos', 'audio/spider-man-homecoming/The Rolling Stones - Can''t You Hear Me Knocking (musify.club).mp3', 'audio/mpeg', 17528991),
    ('marvel-photos', 'audio/the-avengers/Black Veil Brides - Unbroken (musify.club).mp3', 'audio/mpeg', 8410797),
    ('marvel-photos', 'audio/the-avengers/Papa Roach - Even If I Could (musify.club).mp3', 'audio/mpeg', 7920804),
    ('marvel-photos', 'audio/the-avengers/Rise Against - Dirt And Roses (musify.club).mp3', 'audio/mpeg', 7936572),
    ('marvel-photos', 'audio/the-avengers/Scott Weiland - Breath (musify.club).mp3', 'audio/mpeg', 7993867),
    ('marvel-photos', 'audio/the-avengers/Shinedown - I''m Alive (musify.club).mp3', 'audio/mpeg', 8878903),
    ('marvel-photos', 'audio/the-avengers/Soundgarden - Live To Rise (musify.club).mp3', 'audio/mpeg', 11263431),
    ('marvel-photos', 'audio/the-incredible-hulk/Craig Armstrong - A Drop Of Blood (musify.club).mp3', 'audio/mpeg', 3889994),
    ('marvel-photos', 'audio/the-incredible-hulk/Craig Armstrong - Bruce Goes Home (musify.club).mp3', 'audio/mpeg', 3479350),
    ('marvel-photos', 'audio/the-incredible-hulk/Craig Armstrong - Main Title (musify.club).mp3', 'audio/mpeg', 6428042),
    ('marvel-photos', 'audio/the-incredible-hulk/Craig Armstrong - Rocinha Favela (musify.club).mp3', 'audio/mpeg', 7725813),
    ('marvel-photos', 'audio/the-incredible-hulk/Craig Armstrong - Ross'' Team (musify.club).mp3', 'audio/mpeg', 3809527),
    ('marvel-photos', 'audio/the-incredible-hulk/Craig Armstrong - The Arctic (musify.club).mp3', 'audio/mpeg', 6750915),
    ('marvel-photos', 'audio/the-incredible-hulk/Craig Armstrong - The Flower (musify.club).mp3', 'audio/mpeg', 6859584),
    ('marvel-photos', 'audio/thor/Patrick Doyle - A New King (musify.club).mp3', 'audio/mpeg', 7317168),
    ('marvel-photos', 'audio/thor/Patrick Doyle - Chasing The Storm (musify.club).mp3', 'audio/mpeg', 7712140),
    ('marvel-photos', 'audio/thor/Patrick Doyle - Prologue (musify.club).mp3', 'audio/mpeg', 7640042),
    ('marvel-photos', 'audio/thor/Patrick Doyle - Ride To Observatory (musify.club).mp3', 'audio/mpeg', 5286932),
    ('marvel-photos', 'audio/thor/Patrick Doyle - Sons Of Odin (musify.club).mp3', 'audio/mpeg', 4413397),
    ('marvel-photos', 'audio/thor/Patrick Doyle - To Jotunheim (musify.club).mp3', 'audio/mpeg', 5652646),
    ('marvel-photos', 'audio/thor-the-dark-world/Brian Tyler - Asgard (musify.club).mp3', 'audio/mpeg', 4583045),
    ('marvel-photos', 'audio/thor-the-dark-world/Brian Tyler - Battle Of Vanaheim (musify.club).mp3', 'audio/mpeg', 3959265),
    ('marvel-photos', 'audio/thor-the-dark-world/Brian Tyler - Lokasenna (musify.club).mp3', 'audio/mpeg', 6072031),
    ('marvel-photos', 'audio/thor-the-dark-world/Brian Tyler - Origins (musify.club).mp3', 'audio/mpeg', 9169104),
    ('marvel-photos', 'audio/thor-the-dark-world/Brian Tyler - The Trial Of Loki (musify.club).mp3', 'audio/mpeg', 6381337),
    ('marvel-photos', 'audio/thor-the-dark-world/Brian Tyler - Thor The Dark World (musify.club).mp3', 'audio/mpeg', 5207922)
on conflict (bucket, object_key) do nothing;

-- ant-man
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'ant-man');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Ava''s Story', 1, 276, 'Christophe Beck', 'audio/ant-man/Christophe Beck - Ava''s Story (musify.club).mp3'),
    ('Ghost In The Machine', 2, 75, 'Christophe Beck', 'audio/ant-man/Christophe Beck - Ghost In The Machine (musify.club).mp3'),
    ('It Ain''t Over Till The Wasp Lady Stings', 3, 154, 'Christophe Beck', 'audio/ant-man/Christophe Beck - It Ain''t Over Till The Wasp Lady Stings (musify.club).mp3'),
    ('Prologue', 4, 222, 'Christophe Beck', 'audio/ant-man/Christophe Beck - Prologue (musify.club).mp3'),
    ('World''s Greatest Grandma', 5, 94, 'Christophe Beck', 'audio/ant-man/Christophe Beck - World''s Greatest Grandma (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'ant-man'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- avengers-age-of-ultron
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'avengers-age-of-ultron');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Avengers Age Of Ultron Title', 1, 44, 'Brian Tyler', 'audio/avengers-age-of-ultron/Brian Tyler - Avengers Age Of Ultron Title (musify.club).mp3'),
    ('Birth Of Ultron', 2, 186, 'Brian Tyler', 'audio/avengers-age-of-ultron/Brian Tyler - Birth Of Ultron (musify.club).mp3'),
    ('Breaking And Entering', 3, 184, 'Brian Tyler', 'audio/avengers-age-of-ultron/Brian Tyler - Breaking And Entering (musify.club).mp3'),
    ('Rise Together', 4, 144, 'Brian Tyler', 'audio/avengers-age-of-ultron/Brian Tyler - Rise Together (musify.club).mp3'),
    ('Heroes', 5, 128, 'Danny Elfman', 'audio/avengers-age-of-ultron/Danny Elfman - Heroes (musify.club).mp3'),
    ('It Begins', 6, 163, 'Danny Elfman', 'audio/avengers-age-of-ultron/Danny Elfman - It Begins (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'avengers-age-of-ultron'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- captain-america-civil-war
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'captain-america-civil-war');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('A New Recruit', 1, 107, 'Henry Jackman', 'audio/captain-america-civil-war/Henry Jackman - A New Recruit.mp3'),
    ('Ancestral Call', 2, 157, 'Henry Jackman', 'audio/captain-america-civil-war/Henry Jackman - Ancestral Call.mp3'),
    ('Civil War', 3, 266, 'Henry Jackman', 'audio/captain-america-civil-war/Henry Jackman - Civil War.mp3'),
    ('Larger Than Life', 4, 220, 'Henry Jackman', 'audio/captain-america-civil-war/Henry Jackman - Larger Than Life.mp3'),
    ('Standoff', 5, 241, 'Henry Jackman', 'audio/captain-america-civil-war/Henry Jackman - Standoff.mp3'),
    ('Event Horizon', 6, 166, 'Hi-Finesse', 'audio/captain-america-civil-war/Hi-Finesse - Event Horizon.mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'captain-america-civil-war'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- captain-america-first-avenger
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'captain-america-first-avenger');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Captain America Main Titles', 1, 56, 'Alan Silvestri', 'audio/captain-america-first-avenger/Alan Silvestri - Captain America Main Titles (musify.club).mp3'),
    ('Farewell To Bucky', 2, 171, 'Alan Silvestri', 'audio/captain-america-first-avenger/Alan Silvestri - Farewell To Bucky (musify.club).mp3'),
    ('Frozen Wasteland', 3, 114, 'Alan Silvestri', 'audio/captain-america-first-avenger/Alan Silvestri - Frozen Wasteland (musify.club).mp3'),
    ('Hydra Lab', 4, 114, 'Alan Silvestri', 'audio/captain-america-first-avenger/Alan Silvestri - Hydra Lab (musify.club).mp3'),
    ('Schmidt''s Treasure', 5, 182, 'Alan Silvestri', 'audio/captain-america-first-avenger/Alan Silvestri - Schmidt''s Treasure (musify.club).mp3'),
    ('Training The Supersoldier', 6, 69, 'Alan Silvestri', 'audio/captain-america-first-avenger/Alan Silvestri - Training The Supersoldier (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'captain-america-first-avenger'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- captain-america-the-winter-soldier
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'captain-america-the-winter-soldier');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('An Old Friend', 1, 186, 'Henry Jackman', 'audio/captain-america-the-winter-soldier/Henry Jackman - An Old Friend (musify.club).mp3'),
    ('Fury', 2, 247, 'Henry Jackman', 'audio/captain-america-the-winter-soldier/Henry Jackman - Fury (musify.club).mp3'),
    ('Lemurian Star', 3, 186, 'Henry Jackman', 'audio/captain-america-the-winter-soldier/Henry Jackman - Lemurian Star (musify.club).mp3'),
    ('Project Insight', 4, 89, 'Henry Jackman', 'audio/captain-america-the-winter-soldier/Henry Jackman - Project Insight (musify.club).mp3'),
    ('The Smithsonian', 5, 96, 'Henry Jackman', 'audio/captain-america-the-winter-soldier/Henry Jackman - The Smithsonian (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'captain-america-the-winter-soldier'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- doctor-strange
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'doctor-strange');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('A Long Strange Trip', 1, 149, 'Michael Giacchino', 'audio/doctor-strange/Michael Giacchino - A Long Strange Trip (musify.club).mp3'),
    ('Ancient Sorcerer''s Secret', 2, 157, 'Michael Giacchino', 'audio/doctor-strange/Michael Giacchino - Ancient Sorcerer''s Secret (musify.club).mp3'),
    ('Mystery Training', 3, 114, 'Michael Giacchino', 'audio/doctor-strange/Michael Giacchino - Mystery Training (musify.club).mp3'),
    ('Reading Is Fundamental', 4, 100, 'Michael Giacchino', 'audio/doctor-strange/Michael Giacchino - Reading Is Fundamental (musify.club).mp3'),
    ('The Eyes Have It', 5, 84, 'Michael Giacchino', 'audio/doctor-strange/Michael Giacchino - The Eyes Have It (musify.club).mp3'),
    ('The Hands Dealt', 6, 176, 'Michael Giacchino', 'audio/doctor-strange/Michael Giacchino - The Hands Dealt (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'doctor-strange'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- guardians-of-the-galaxy-vol-2
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'guardians-of-the-galaxy-vol-2');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Family History', 1, 229, 'Tyler Bates', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Family History (musify.club).mp3'),
    ('Groot Expectations', 2, 118, 'Tyler Bates', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Groot Expectations (musify.club).mp3'),
    ('Showtime A-Holes', 3, 88, 'Tyler Bates', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Showtime A-Holes (musify.club).mp3'),
    ('Space Chase', 4, 201, 'Tyler Bates', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Space Chase (musify.club).mp3'),
    ('The Mantis Touch', 5, 114, 'Tyler Bates', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - The Mantis Touch (musify.club).mp3'),
    ('Vs The Abilisk', 6, 155, 'Tyler Bates', 'audio/guardians-of-the-galaxy-vol-2/Tyler Bates - Vs The Abilisk (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'guardians-of-the-galaxy-vol-2'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- iron-man
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'iron-man');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Driving With The Top Down', 1, 192, 'Ramin Djawadi', 'audio/iron-man/Ramin Djawadi - Driving With The Top Down (OST Iron man Железный человек 2008).mp3'),
    ('Fireman', 2, 132, 'Ramin Djawadi', 'audio/iron-man/Ramin Djawadi - Fireman (OST _Ironman_ (2008)).mp3'),
    ('Iron Man', 3, 212, 'Ramin Djawadi', 'audio/iron-man/Ramin Djawadi - Iron Man.mp3'),
    ('Mark I', 4, 236, 'Ramin Djawadi', 'audio/iron-man/Ramin Djawadi - Mark I (OST Iron Man 1).mp3'),
    ('Mark II - Iron Man OST', 5, 169, 'Ramin Djawadi', 'audio/iron-man/Ramin Djawadi - Mark II - Iron Man OST.mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'iron-man'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- spider-man-homecoming
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'spider-man-homecoming');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Going Up The Country', 1, 172, 'Canned Heat', 'audio/spider-man-homecoming/Canned Heat - Going Up The Country (musify.club).mp3'),
    ('Cineramascope', 2, 195, 'Galactic, Troy Trombone Shorty Andrews, Corey Henry', 'audio/spider-man-homecoming/Galactic, Troy Trombone Shorty Andrews, Corey Henry - Cineramascope (musify.club).mp3'),
    ('Blitzkrieg Bop', 3, 133, 'Ramones', 'audio/spider-man-homecoming/Ramones - Blitzkrieg Bop (musify.club).mp3'),
    ('Do It Betta', 4, 94, 'Scip The Great', 'audio/spider-man-homecoming/Scip The Great - Do It Betta (musify.club).mp3'),
    ('A Buena Vista', 5, 194, 'Soneros De Verdad', 'audio/spider-man-homecoming/Soneros De Verdad - A Buena Vista (musify.club).mp3'),
    ('Can''t You Hear Me Knocking', 6, 438, 'The Rolling Stones', 'audio/spider-man-homecoming/The Rolling Stones - Can''t You Hear Me Knocking (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'spider-man-homecoming'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- the-avengers
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'the-avengers');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Unbroken', 1, 208, 'Black Veil Brides', 'audio/the-avengers/Black Veil Brides - Unbroken (musify.club).mp3'),
    ('Even If I Could', 2, 198, 'Papa Roach', 'audio/the-avengers/Papa Roach - Even If I Could (musify.club).mp3'),
    ('Dirt And Roses', 3, 194, 'Rise Against', 'audio/the-avengers/Rise Against - Dirt And Roses (musify.club).mp3'),
    ('Breath', 4, 198, 'Scott Weiland', 'audio/the-avengers/Scott Weiland - Breath (musify.club).mp3'),
    ('I''m Alive', 5, 220, 'Shinedown', 'audio/the-avengers/Shinedown - I''m Alive (musify.club).mp3'),
    ('Live To Rise', 6, 282, 'Soundgarden', 'audio/the-avengers/Soundgarden - Live To Rise (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'the-avengers'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- the-incredible-hulk
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'the-incredible-hulk');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('A Drop Of Blood', 1, 95, 'Craig Armstrong', 'audio/the-incredible-hulk/Craig Armstrong - A Drop Of Blood (musify.club).mp3'),
    ('Bruce Goes Home', 2, 85, 'Craig Armstrong', 'audio/the-incredible-hulk/Craig Armstrong - Bruce Goes Home (musify.club).mp3'),
    ('Main Title', 3, 159, 'Craig Armstrong', 'audio/the-incredible-hulk/Craig Armstrong - Main Title (musify.club).mp3'),
    ('Rocinha Favela', 4, 191, 'Craig Armstrong', 'audio/the-incredible-hulk/Craig Armstrong - Rocinha Favela (musify.club).mp3'),
    ('Ross'' Team', 5, 93, 'Craig Armstrong', 'audio/the-incredible-hulk/Craig Armstrong - Ross'' Team (musify.club).mp3'),
    ('The Arctic', 6, 167, 'Craig Armstrong', 'audio/the-incredible-hulk/Craig Armstrong - The Arctic (musify.club).mp3'),
    ('The Flower', 7, 170, 'Craig Armstrong', 'audio/the-incredible-hulk/Craig Armstrong - The Flower (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'the-incredible-hulk'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- thor
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'thor');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('A New King', 1, 181, 'Patrick Doyle', 'audio/thor/Patrick Doyle - A New King (musify.club).mp3'),
    ('Chasing The Storm', 2, 191, 'Patrick Doyle', 'audio/thor/Patrick Doyle - Chasing The Storm (musify.club).mp3'),
    ('Prologue', 3, 189, 'Patrick Doyle', 'audio/thor/Patrick Doyle - Prologue (musify.club).mp3'),
    ('Ride To Observatory', 4, 131, 'Patrick Doyle', 'audio/thor/Patrick Doyle - Ride To Observatory (musify.club).mp3'),
    ('Sons Of Odin', 5, 109, 'Patrick Doyle', 'audio/thor/Patrick Doyle - Sons Of Odin (musify.club).mp3'),
    ('To Jotunheim', 6, 140, 'Patrick Doyle', 'audio/thor/Patrick Doyle - To Jotunheim (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'thor'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

-- thor-the-dark-world
delete from tracks where soundtrack_id = (select s.id from soundtracks s join movies m on m.id = s.movie_id where m.slug = 'thor-the-dark-world');
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select s.id, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Asgard', 1, 115, 'Brian Tyler', 'audio/thor-the-dark-world/Brian Tyler - Asgard (musify.club).mp3'),
    ('Battle Of Vanaheim', 2, 99, 'Brian Tyler', 'audio/thor-the-dark-world/Brian Tyler - Battle Of Vanaheim (musify.club).mp3'),
    ('Lokasenna', 3, 152, 'Brian Tyler', 'audio/thor-the-dark-world/Brian Tyler - Lokasenna (musify.club).mp3'),
    ('Origins', 4, 229, 'Brian Tyler', 'audio/thor-the-dark-world/Brian Tyler - Origins (musify.club).mp3'),
    ('The Trial Of Loki', 5, 160, 'Brian Tyler', 'audio/thor-the-dark-world/Brian Tyler - The Trial Of Loki (musify.club).mp3'),
    ('Thor The Dark World', 6, 130, 'Brian Tyler', 'audio/thor-the-dark-world/Brian Tyler - Thor The Dark World (musify.club).mp3')
) as t(title, num, secs, artist, key)
join movies m on m.slug = 'thor-the-dark-world'
join soundtracks s on s.movie_id = m.id
join media_objects mo on mo.bucket = 'marvel-photos' and mo.object_key = t.key;

delete from media_objects mo
where not exists (select 1 from movie_images x where x.media_object_id = mo.id)
  and not exists (select 1 from character_images x where x.media_object_id = mo.id)
  and not exists (select 1 from person_images x where x.media_object_id = mo.id)
  and not exists (select 1 from soundtracks x where x.cover_media_id = mo.id)
  and not exists (select 1 from tracks x where x.audio_media_id = mo.id);
